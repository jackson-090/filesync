import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import '../../models/device.dart';

class NetworkService extends ChangeNotifier {
  static const int discoveryPort = 55555;
  static const String multicastAddr = '224.0.0.1';

  final List<Device> _devices = [];
  bool _isDiscovering = false;
  RawDatagramSocket? _udpSocket;
  Timer? _broadcastTimer;
  Timer? _cleanupTimer;
  String _deviceName = Platform.isAndroid ? 'Android 手机' : 'Windows 电脑';
  bool _loadedConfig = false;

  List<Device> get devices => List.unmodifiable(_devices);
  bool get isDiscovering => _isDiscovering;
  String get deviceName => _deviceName;
  int _tcpPort = 9876;
  int get tcpPort => _tcpPort;
  String? _localIp;

  void setTcpPort(int port) {
    _tcpPort = port;
  }

  Future<void> _loadConfig() async {
    if (_loadedConfig) return;
    _loadedConfig = true;
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File(
        '${dir.path}${Platform.pathSeparator}FileSync${Platform.pathSeparator}config.json',
      );
      if (await file.exists()) {
        final cfg = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
        _deviceName = cfg['deviceName'] as String? ?? _deviceName;
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> _saveConfig() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final syncDir =
          Directory('${dir.path}${Platform.pathSeparator}FileSync');
      if (!await syncDir.exists()) {
        await syncDir.create(recursive: true);
      }
      final file = File(
        '${syncDir.path}${Platform.pathSeparator}config.json',
      );
      await file.writeAsString(jsonEncode({'deviceName': _deviceName}));
    } catch (_) {}
  }

  void setDeviceName(String name) {
    _deviceName = name;
    notifyListeners();
    _sendBroadcast();
    _saveConfig();
  }

  Future<void> discoverDevices() async {
    if (_isDiscovering) return;
    _isDiscovering = true;
    notifyListeners();

    await _startDiscovery();
  }

  Future<void> _startDiscovery() async {
    await _loadConfig();
    _localIp = await _getLocalIp();
    await _stopListening();
    await _tryStartUdp();

    _isDiscovering = false;
    notifyListeners();
  }

  Future<String> _getLocalIp() async {
    try {
      final interfaces = await NetworkInterface.list();
      for (final interface in interfaces) {
        for (final addr in interface.addresses) {
          if (addr.type == InternetAddressType.IPv4 && !addr.isLoopback) {
            return addr.address;
          }
        }
      }
    } catch (_) {}
    return '127.0.0.1';
  }

  Future<void> _tryStartUdp() async {
    try {
      _udpSocket = await RawDatagramSocket.bind(
        InternetAddress.anyIPv4,
        discoveryPort,
      );
    } catch (_) {
      return;
    }

    try {
      _udpSocket!.joinMulticast(InternetAddress(multicastAddr));
    } catch (_) {}

    try {
      _udpSocket!.broadcastEnabled = true;
    } catch (_) {}

    _sendBroadcast();

    _broadcastTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      _sendBroadcast();
    });

    _udpSocket!.listen(_handlePacket);

    _cleanupTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      _cleanupStaleDevices();
    });
  }

  void _handlePacket(RawSocketEvent event) {
    if (event != RawSocketEvent.read) return;
    final datagram = _udpSocket?.receive();
    if (datagram == null) return;
    if (datagram.address.address == _localIp) return;

    try {
      final data =
          jsonDecode(utf8.decode(datagram.data)) as Map<String, dynamic>;
      _addOrUpdateDevice(
        id: data['id'] as String,
        name: data['name'] as String,
        type:
            data['type'] == 'windows' ? DeviceType.windows : DeviceType.android,
        ip: datagram.address.address,
        port: data['port'] as int? ?? _tcpPort,
      );
    } catch (_) {}
  }

  void _addOrUpdateDevice({
    required String id,
    required String name,
    required DeviceType type,
    required String ip,
    required int port,
  }) {
    final idx = _devices.indexWhere((d) => d.id == id);
    final wasConnected = idx >= 0 ? _devices[idx].isConnected : false;
    final device = Device(
      id: id,
      name: name,
      type: type,
      ip: ip,
      port: port,
      isConnected: wasConnected, // preserve connected state across UDP updates
      lastSeen: DateTime.now(),
    );
    if (idx >= 0) {
      _devices[idx] = device;
    } else {
      _devices.add(device);
    }
    notifyListeners();
  }

  void _sendBroadcast() {
    if (_udpSocket == null) return;
    final message = jsonEncode({
      'id': _localIp ?? 'unknown',
      'name': _deviceName,
      'type': Platform.isAndroid ? 'android' : 'windows',
      'port': _tcpPort,
    });
    final data = utf8.encode(message);

    // Send to multicast group
    try {
      _udpSocket!.send(
        data,
        InternetAddress(multicastAddr),
        discoveryPort,
      );
    } catch (_) {}

    // Also send to broadcast for wider reachability
    try {
      _udpSocket!.send(
        data,
        InternetAddress('255.255.255.255'),
        discoveryPort,
      );
    } catch (_) {}
  }

  void _cleanupStaleDevices() {
    final now = DateTime.now();
    final before = _devices.length;
    _devices.removeWhere(
      (d) => !d.id.startsWith('manual-') &&
          now.difference(d.lastSeen).inSeconds > 20,
    );
    if (_devices.length < before) notifyListeners();
  }

  Future<Device> addDeviceManually({
    required String ip,
    int? port,
  }) async {
    final p = port ?? _tcpPort;

    final device = Device(
      id: 'manual-$ip',
      name: ip,
      type: DeviceType.android,
      ip: ip,
      port: p,
      isConnected: false,
      lastSeen: DateTime.now(),
    );
    final idx = _devices.indexWhere((d) => d.id == device.id);
    if (idx >= 0) {
      _devices[idx] = device;
    } else {
      _devices.add(device);
    }
    notifyListeners();
    return device;
  }

  Future<bool> connectToDevice(Device device) async {
    try {
      final socket = await Socket.connect(
        device.ip,
        device.port,
        timeout: const Duration(seconds: 3),
      );
      socket.destroy();
    } catch (_) {
      return false;
    }
    final idx = _devices.indexWhere((d) => d.id == device.id);
    if (idx != -1) {
      _devices[idx] = _devices[idx].copyWith(isConnected: true);
      notifyListeners();
    }
    return true;
  }

  Future<void> disconnectFromDevice(Device device) async {
    final idx = _devices.indexWhere((d) => d.id == device.id);
    if (idx != -1) {
      _devices[idx] = _devices[idx].copyWith(isConnected: false);
      notifyListeners();
    }
  }

  Future<void> _stopListening() async {
    _broadcastTimer?.cancel();
    _broadcastTimer = null;
    _cleanupTimer?.cancel();
    _cleanupTimer = null;
    try {
      _udpSocket?.close();
    } catch (_) {}
    _udpSocket = null;
  }

  @override
  void dispose() {
    _stopListening();
    super.dispose();
  }
}
