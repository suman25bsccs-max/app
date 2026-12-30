enum NotificationCategory {
  leak,
  offline,
  lowBattery,
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.sensorId,
    required this.title,
    required this.message,
    required this.category,
    required this.timestamp,
    this.isRead = false,
  });

  final String id;
  final String sensorId;
  final String title;
  final String message;
  final NotificationCategory category;
  final DateTime timestamp;
  final bool isRead;

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      sensorId: sensorId,
      title: title,
      message: message,
      category: category,
      timestamp: timestamp,
      isRead: isRead ?? this.isRead,
    );
  }
}
