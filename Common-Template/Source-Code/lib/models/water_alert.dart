enum AlertSeverity {
  critical,
  warning,
  info,
}

class WaterAlert {
  const WaterAlert({
    required this.id,
    required this.sensorId,
    required this.sensorName,
    required this.title,
    required this.location,
    required this.floor,
    required this.timestamp,
    required this.severity,
    required this.flowRateLpm,
    this.isResolved = false,
  });

  final String id;
  final String sensorId;
  final String sensorName;
  final String title;
  final String location;
  final int floor;
  final DateTime timestamp;
  final AlertSeverity severity;
  final double flowRateLpm;
  final bool isResolved;

  WaterAlert copyWith({bool? isResolved}) {
    return WaterAlert(
      id: id,
      sensorId: sensorId,
      sensorName: sensorName,
      title: title,
      location: location,
      floor: floor,
      timestamp: timestamp,
      severity: severity,
      flowRateLpm: flowRateLpm,
      isResolved: isResolved ?? this.isResolved,
    );
  }
}
