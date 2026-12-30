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
}
