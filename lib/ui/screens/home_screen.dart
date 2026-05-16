import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../generated/l10n.dart';
import '../../models/device.dart';
import '../../models/transfer_task.dart';
import '../../services/network/network_service.dart';
import '../../services/transfer/transfer_service.dart';
import '../../services/history/history_service.dart';
import '../../services/file/file_service.dart';
import '../../services/platform/firewall_service.dart';
import '../widgets/device_list.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(s.appTitle),
        actions: [
          if (_selectedIndex == 0)
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () {
                context.read<NetworkService>().discoverDevices();
              },
            ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: const [
          DeviceDiscoveryScreen(),
          TransferScreen(),
          HistoryScreen(),
          SettingsScreen(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.devices),
            label: s.devices,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.file_upload),
            label: s.transfer,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.history),
            label: s.history,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.settings),
            label: s.settings,
          ),
        ],
      ),
    );
  }
}

// ============================================================
// Device Discovery Screen
// ============================================================
class DeviceDiscoveryScreen extends StatelessWidget {
  const DeviceDiscoveryScreen({super.key});

  void _showAddDeviceDialog(BuildContext context, NetworkService networkService) {
    final s = S.of(context);
    final ipCtrl = TextEditingController();
    final portCtrl = TextEditingController(
      text: networkService.tcpPort.toString(),
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.addDeviceManually),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: ipCtrl,
              decoration: InputDecoration(
                labelText: s.ipAddress,
                hintText: '192.168.1.x',
                border: const OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: portCtrl,
              decoration: InputDecoration(
                labelText: s.portNumber,
                border: const OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () async {
              final ip = ipCtrl.text.trim();
              final port = int.tryParse(portCtrl.text.trim()) ?? networkService.tcpPort;
              if (ip.isNotEmpty) {
                final device = await networkService.addDeviceManually(
                  ip: ip,
                  port: port,
                );
                final ok = await networkService.connectToDevice(device);
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                  if (!ok) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(s.cannotReachDevice)),
                    );
                  }
                }
              }
            },
            child: Text(s.addDevice),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final networkService = context.watch<NetworkService>();

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  s.discoverDevices,
                  style: Theme.of(context).textTheme.displaySmall,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.add),
                onPressed: () =>
                    _showAddDeviceDialog(context, networkService),
                tooltip: s.addDeviceManually,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: networkService.isDiscovering
                ? const Center(child: CircularProgressIndicator())
                : networkService.devices.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.devices_other, size: 64),
                            const SizedBox(height: 16),
                            Text(s.noDevicesFound,
                                style: Theme.of(context).textTheme.bodyMedium),
                            const SizedBox(height: 8),
                            Text(
                              s.addDeviceManually,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                ElevatedButton(
                                  onPressed: () => networkService
                                      .discoverDevices(),
                                  child: Text(s.refresh),
                                ),
                                const SizedBox(width: 12),
                                OutlinedButton.icon(
                                  onPressed: () => _showAddDeviceDialog(
                                      context, networkService),
                                  icon: const Icon(Icons.add, size: 18),
                                  label: Text(s.addDeviceManually),
                                ),
                              ],
                            ),
                          ],
                        ),
                      )
                    : DeviceList(
                        devices: networkService.devices,
                        networkService: networkService,
                      ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// Transfer Screen
// ============================================================
class TransferScreen extends StatefulWidget {
  const TransferScreen({super.key});

  @override
  State<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen> {
  List<File> _selectedFiles = [];
  Device? _selectedDevice;
  bool _isSending = false;

  Future<void> _pickFiles() async {
    final fileService = context.read<FileService>();
    final files = await fileService.pickFiles();
    if (files.isNotEmpty) {
      setState(() {
        _selectedFiles = files;
      });
    }
  }

  Future<void> _sendFiles() async {
    if (_selectedDevice == null || _selectedFiles.isEmpty) return;
    setState(() => _isSending = true);

    final transferService = context.read<TransferService>();
    try {
      await transferService.sendFiles(
        files: _selectedFiles,
        host: _selectedDevice!.ip,
        port: _selectedDevice!.port,
        savePath: '',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${S.of(context).cannotReachDevice}: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _selectedFiles.clear();
          _isSending = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final networkService = context.watch<NetworkService>();
    final transferService = context.watch<TransferService>();
    final connectedDevices =
        networkService.devices.where((d) => d.isConnected).toList();
    // Show active + recently completed (last 5s) + failed tasks
    final allTasks = transferService.tasks;
    final now = DateTime.now();
    final displayTasks = allTasks.where((t) {
      if (t.status == TransferStatus.transferring ||
          t.status == TransferStatus.waiting) {
        return true;
      }
      if (t.status == TransferStatus.failed) {
        return true;
      }
      if (t.status == TransferStatus.completed &&
          t.completedAt != null &&
          now.difference(t.completedAt!).inSeconds < 5) {
        return true;
      }
      return false;
    }).toList();

    // Clear stale selection if the device is no longer connected
    if (_selectedDevice != null &&
        !connectedDevices.any((d) => d.id == _selectedDevice!.id)) {
      _selectedDevice = null;
    }

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.transfer, style: Theme.of(context).textTheme.displaySmall),
          const SizedBox(height: 16),

          // Destination device selector
          Text(s.destination,
              style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 8),
          DropdownButtonFormField<Device>(
            initialValue: _selectedDevice,
            hint: Text(connectedDevices.isEmpty
                ? '请先在设备页连接'
                : s.destination),
            items: connectedDevices
                .map((d) => DropdownMenuItem(
                      value: d,
                      child: Text('${d.name} (${d.ip})'),
                    ))
                .toList(),
            onChanged: (d) => setState(() => _selectedDevice = d),
            decoration: InputDecoration(
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12)),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
          const SizedBox(height: 16),

          // File selection
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickFiles,
                  icon: const Icon(Icons.folder_open),
                  label: Text(s.selectFiles),
                ),
              ),
            ],
          ),
          if (_selectedFiles.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              '${_selectedFiles.length} ${s.files}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            ..._selectedFiles.map((f) {
              final stat = f.statSync();
              return ListTile(
                dense: true,
                leading: const Icon(Icons.insert_drive_file, size: 20),
                title: Text(f.uri.pathSegments.last, maxLines: 1),
                trailing: Text(
                  _formatSize(stat.size),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              );
            }),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isSending ? null : _sendFiles,
                icon: const Icon(Icons.send),
                label: Text(s.startTransfer),
              ),
            ),
          ],
          const SizedBox(height: 24),

          // Active transfers
          if (displayTasks.isNotEmpty) ...[
            Text(s.progress, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            ...displayTasks.map((task) => _TransferProgressCard(task: task)),
          ],

          if (displayTasks.isEmpty && _selectedFiles.isEmpty)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.cloud_upload_outlined,
                        size: 64, color: Colors.grey),
                    const SizedBox(height: 16),
                    Text(s.selectFiles,
                        style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }
}

class _TransferProgressCard extends StatelessWidget {
  final TransferTask task;
  const _TransferProgressCard({required this.task});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isActive = task.status == TransferStatus.transferring;
    final isDone = task.status == TransferStatus.completed;
    final isFailed = task.status == TransferStatus.failed;
    final isWaiting = task.status == TransferStatus.waiting;

    IconData icon;
    Color iconColor;
    if (isDone) {
      icon = Icons.check_circle;
      iconColor = Colors.green;
    } else if (isFailed) {
      icon = Icons.error;
      iconColor = cs.error;
    } else if (task.isIncoming) {
      icon = Icons.download;
      iconColor = cs.primary;
    } else {
      icon = Icons.upload;
      iconColor = cs.primary;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: iconColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(task.fileName,
                      style: Theme.of(context).textTheme.bodyMedium),
                ),
                if (isDone)
                  const Text('完成',
                      style: TextStyle(color: Colors.green, fontSize: 12))
                else if (isFailed)
                  Text('失败',
                      style: TextStyle(color: cs.error, fontSize: 12))
                else if (isWaiting)
                  Text('等待中...',
                      style: Theme.of(context).textTheme.bodySmall)
                else
                  Text('${(task.progress * 100).toStringAsFixed(0)}%',
                      style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
            if (isActive || isWaiting) ...[
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: isWaiting ? null : task.progress,
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Text(_formatSize(task.transferredBytes),
                      style: Theme.of(context).textTheme.bodySmall),
                  Text(' / ${_formatSize(task.fileSize)}',
                      style: Theme.of(context).textTheme.bodySmall),
                  const Spacer(),
                  if (isActive)
                    Text(task.speedFormatted,
                        style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ],
            if (isFailed && task.error != null) ...[
              const SizedBox(height: 4),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: cs.error.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(task.error!,
                    style: TextStyle(color: cs.error, fontSize: 12)),
              ),
            ],
            if (isDone) ...[
              const SizedBox(height: 4),
              const Row(
                children: [
                  Icon(Icons.check, size: 14, color: Colors.green),
                  SizedBox(width: 4),
                  Text('已保存到接收设备',
                      style: TextStyle(color: Colors.green, fontSize: 12)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }
}

// ============================================================
// History Screen
// ============================================================
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final historyService = context.watch<HistoryService>();
    final records = historyService.history;

    return Scaffold(
      body: records.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.history, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(s.history,
                      style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Text(s.history,
                          style: Theme.of(context).textTheme.displaySmall),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: () => historyService.clearAll(),
                        icon: const Icon(Icons.delete_outline, size: 18),
                        label: Text(s.clearHistory),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: records.length,
                    itemBuilder: (context, index) {
                      final task = records[index];
                      return ListTile(
                        leading: CircleAvatar(
                          radius: 18,
                          backgroundColor:
                              task.status == TransferStatus.completed
                                  ? Colors.green.withValues(alpha: 0.1)
                                  : Colors.red.withValues(alpha: 0.1),
                          child: Icon(
                            task.status == TransferStatus.completed
                                ? Icons.check
                                : Icons.close,
                            size: 18,
                            color: task.status == TransferStatus.completed
                                ? Colors.green
                                : Colors.red,
                          ),
                        ),
                        title: Text(task.fileName, maxLines: 1),
                        subtitle: Text(
                          '${task.fileSizeFormatted}${task.destinationDeviceId != null ? '  •  ${s.sending}' : '  •  ${s.receiving}'}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        trailing: Text(
                          task.completedAt != null
                              ? '${task.completedAt!.month}/${task.completedAt!.day}'
                              : '',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

// ============================================================
// Settings Screen
// ============================================================
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _nameController = TextEditingController();
  String _lastLoadedName = '';
  bool _userEdited = false;
  String _savePath = '';

  @override
  void initState() {
    super.initState();
    final networkService = context.read<NetworkService>();
    _nameController.text = networkService.deviceName;
    _lastLoadedName = networkService.deviceName;
    _nameController.addListener(() {
      if (_nameController.text != _lastLoadedName) {
        _userEdited = true;
      }
    });
    _loadSavePath();
  }

  Future<void> _loadSavePath() async {
    final path = await context.read<FileService>().getSaveDirectory();
    if (mounted) setState(() => _savePath = path.path);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final networkService = context.watch<NetworkService>();

    // Sync controller if name was loaded from config after init
    if (!_userEdited && networkService.deviceName != _nameController.text) {
      _nameController.text = networkService.deviceName;
      _lastLoadedName = networkService.deviceName;
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(s.settings, style: Theme.of(context).textTheme.displaySmall),
        const SizedBox(height: 24),

        // Device name
        Text(s.deviceNameLabel,
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        TextField(
          controller: _nameController,
          decoration: InputDecoration(
            labelText: s.deviceNameLabel,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
          onSubmitted: (name) {
            if (name.trim().isNotEmpty) {
              networkService.setDeviceName(name.trim());
            }
          },
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () {
              final name = _nameController.text.trim();
              if (name.isNotEmpty) {
                networkService.setDeviceName(name);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(s.deviceNameSaved)),
                );
              }
            },
            child: Text(s.save),
          ),
        ),
        const SizedBox(height: 24),
        const Divider(),
        const SizedBox(height: 8),

        // Windows firewall fix
        if (Platform.isWindows) ...[
          ListTile(
            leading: const Icon(Icons.security),
            title: const Text('Windows 防火墙修复'),
            subtitle: const Text('若传输无反应，点此添加防火墙规则'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final ok = await FirewallService.addFirewallRuleElevated(
                  networkService.tcpPort);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(ok ? '防火墙规则已添加' : '操作取消或失败'),
                  ),
                );
              }
            },
          ),
          const Divider(),
          const SizedBox(height: 8),
        ],

        // Theme
        Text(s.theme, style: Theme.of(context).textTheme.titleMedium),
        ListTile(
          title: Text(s.theme),
          subtitle: Text(
            Theme.of(context).brightness == Brightness.dark
                ? s.darkMode
                : s.lightMode,
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            // Theme switching handled via system settings for now
          },
        ),
        const Divider(),
        const SizedBox(height: 8),

        // About
        ListTile(
          title: Text(s.versionLabel),
          subtitle: const Text('1.0.0'),
        ),
        const SizedBox(height: 24),
        const Divider(),
        const SizedBox(height: 8),

        // Help Center
        Text(s.helpCenter, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Android
                Row(children: [
                  const Icon(Icons.android, size: 20),
                  const SizedBox(width: 8),
                  Text('Android',
                      style: Theme.of(context).textTheme.titleSmall),
                ]),
                const SizedBox(height: 8),
                Text(s.savePathLabel,
                    style: TextStyle(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.6),
                        fontSize: 12)),
                const SizedBox(height: 4),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .surfaceContainerHighest
                        .withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Android/data/com.example.filesync/files/FileSync/',
                    style: TextStyle(
                        fontFamily: 'monospace', fontSize: 12),
                  ),
                ),
                const SizedBox(height: 8),
                Text(s.howToFind,
                    style: TextStyle(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.6),
                        fontSize: 12)),
                const SizedBox(height: 4),
                Text(
                  s.isZh
                      ? '打开手机「文件管理器」→ 内部存储 → Android → data → com.example.filesync → files → FileSync'
                      : 'Open "Files" app → Internal Storage → Android → data → com.example.filesync → files → FileSync',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 16),

                // Windows
                Row(children: [
                  const Icon(Icons.computer, size: 20),
                  const SizedBox(width: 8),
                  Text('Windows',
                      style: Theme.of(context).textTheme.titleSmall),
                ]),
                const SizedBox(height: 8),
                Text(s.savePathLabel,
                    style: TextStyle(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.6),
                        fontSize: 12)),
                const SizedBox(height: 4),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .surfaceContainerHighest
                        .withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Documents\\FileSync\\',
                    style: TextStyle(
                        fontFamily: 'monospace', fontSize: 12),
                  ),
                ),
                const SizedBox(height: 8),
                Text(s.howToFind,
                    style: TextStyle(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.6),
                        fontSize: 12)),
                const SizedBox(height: 4),
                Text(
                  s.isZh
                      ? '打开「文件资源管理器」→ 文档 → FileSync 文件夹'
                      : 'Open "File Explorer" → Documents → FileSync folder',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 16),

                // Current device save path
                Row(children: [
                  const Icon(Icons.folder, size: 20),
                  const SizedBox(width: 8),
                  Text(s.isZh ? '当前设备' : 'This Device',
                      style: Theme.of(context).textTheme.titleSmall),
                ]),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .surfaceContainerHighest
                        .withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _savePath.isNotEmpty ? _savePath : '...',
                    style: const TextStyle(
                        fontFamily: 'monospace', fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
