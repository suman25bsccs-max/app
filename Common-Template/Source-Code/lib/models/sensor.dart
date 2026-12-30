enum SensorStatus {
  active,
  leakDetected,
  offline,
}

class WaterSensor {
  const WaterSensor({
    required this.id,
    required this.name,
    required this.floor,
    required this.room,
    required this.x,
    required this.y,
    required this.status,
    required this.moistureLevel,
    required this.flowRateLpm,
    required this.batteryPercent,
    required this.lastUpdated,
  });

  final String id;
  final String name;
  final int floor;
  final String room;
  final double x;
  final double y;
  final SensorStatus status;
  final int moistureLevel;
  final double flowRateLpm;
  final int batteryPercent;
  final DateTime lastUpdated;

  bool get isOnline => status != SensorStatus.offline;
  bool get hasLeak => status == SensorStatus.leakDetected;

  WaterSensor copyWith({
    String? name,
    int? floor,
    String? room,
    double? x,
    double? y,
    SensorStatus? status,
    int? moistureLevel,
    double? flowRateLpm,
    int? batteryPercent,
    DateTime? lastUpdated,
  }) {
    return WaterSensor(
      id: id,
      name: name ?? this.name,
      floor: floor ?? this.floor,
      room: room ?? this.room,
      x: x ?? this.x,
      y: y ?? this.y,
      status: status ?? this.status,
      moistureLevel: moistureLevel ?? this.moistureLevel,
      flowRateLpm: flowRateLpm ?? this.flowRateLpm,
      batteryPercent: batteryPercent ?? this.batteryPercent,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'floor': floor,
        'room': room,
        'x': x,
        'y': y,
        'status': status.name,
        'moistureLevel': moistureLevel,
        'flowRateLpm': flowRateLpm,
        'batteryPercent': batteryPercent,
        'lastUpdated': lastUpdated.toIso8601String(),
      };

  factory WaterSensor.fromJson(Map<String, dynamic> json) {
    final statusName = json['status'] as String? ?? 'active';
    final status = SensorStatus.values.firstWhere(
      (e) => e.name == statusName,
      orElse: () => SensorStatus.active,
    );
    return WaterSensor(
      id: json['id'] as String? ?? 'SN-000',
      name: json['name'] as String? ?? 'Water Sensor',
      floor: (json['floor'] as num?)?.toInt() ?? 1,
      room: json['room'] as String? ?? 'Kitchen',
      x: (json['x'] as num?)?.toDouble() ?? 0.5,
      y: (json['y'] as num?)?.toDouble() ?? 0.5,
      status: status,
      moistureLevel: (json['moistureLevel'] as num?)?.toInt() ?? 12,
      flowRateLpm: (json['flowRateLpm'] as num?)?.toDouble() ?? 0.4,
      batteryPercent: (json['batteryPercent'] as num?)?.toInt() ?? 100,
      lastUpdated: DateTime.tryParse(json['lastUpdated'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
