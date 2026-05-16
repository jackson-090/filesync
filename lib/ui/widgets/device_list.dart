import 'package:flutter/material.dart';
import '../../generated/l10n.dart';
import '../../models/device.dart';
import '../../services/network/network_service.dart';

class DeviceList extends StatelessWidget {
  final List<Device> devices;
  final NetworkService networkService;

  const DeviceList({
    super.key,
    required this.devices,
    required this.networkService,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: devices.length,
      itemBuilder: (context, index) {
        final device = devices[index];
        return DeviceCard(
          device: device,
          networkService: networkService,
        );
      },
    );
  }
}

class DeviceCard extends StatefulWidget {
  final Device device;
  final NetworkService networkService;

  const DeviceCard({
    super.key,
    required this.device,
    required this.networkService,
  });

  @override
  State<DeviceCard> createState() => _DeviceCardState();
}

class _DeviceCardState extends State<DeviceCard> {
  bool _connecting = false;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final device = widget.device;
    final networkService = widget.networkService;

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor:
              Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
          child: Icon(
            device.type == DeviceType.android ? Icons.android : Icons.computer,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        title: Text(device.name),
        subtitle: Text(
          '${device.type == DeviceType.android ? 'Android' : 'Windows'} • ${device.ip}',
        ),
        trailing: device.isConnected
            ? FilledButton(
                onPressed: () => networkService.disconnectFromDevice(device),
                child: Text(s.disconnect),
              )
            : OutlinedButton(
                onPressed: _connecting
                    ? null
                    : () async {
                        final messenger = ScaffoldMessenger.of(context);
                        setState(() => _connecting = true);
                        final ok =
                            await networkService.connectToDevice(device);
                        if (mounted) {
                          setState(() => _connecting = false);
                          if (!ok) {
                            messenger.showSnackBar(
                              SnackBar(content: Text(s.cannotReachDevice)),
                            );
                          }
                        }
                      },
                child: _connecting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(s.connect),
              ),
      ),
    );
  }
}
