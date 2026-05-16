enum DeviceType {
  android,
  windows,
}

class Device {
  final String id;
  final String name;
  final DeviceType type;
  final String ip;
  final int port;
  final bool isConnected;
  final DateTime lastSeen;

  Device({
    required this.id,
    required this.name,
    required this.type,
    required this.ip,
    this.port = 8080,
    this.isConnected = false,
    required this.lastSeen,
  });

  // Factory method to create a device from JSON
  factory Device.fromJson(Map<String, dynamic> json) {
    return Device(
      id: json['id'] as String,
      name: json['name'] as String,
      type: DeviceType.values.firstWhere(
        (type) => type.toString().split('.').last == json['type'],
        orElse: () => DeviceType.android,
      ),
      ip: json['ip'] as String,
      port: json['port'] as int? ?? 8080,
      isConnected: json['isConnected'] as bool? ?? false,
      lastSeen: DateTime.parse(json['lastSeen'] as String),
    );
  }

  // Convert device to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type.toString().split('.').last,
      'ip': ip,
      'port': port,
      'isConnected': isConnected,
      'lastSeen': lastSeen.toIso8601String(),
    };
  }

  // Copy with method for immutability
  Device copyWith({
    String? id,
    String? name,
    DeviceType? type,
    String? ip,
    int? port,
    bool? isConnected,
    DateTime? lastSeen,
  }) {
    return Device(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      ip: ip ?? this.ip,
      port: port ?? this.port,
      isConnected: isConnected ?? this.isConnected,
      lastSeen: lastSeen ?? this.lastSeen,
    );
  }

  @override
  String toString() {
    return 'Device{id: $id, name: $name, type: $type, ip: $ip, port: $port, isConnected: $isConnected, lastSeen: $lastSeen}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Device &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}