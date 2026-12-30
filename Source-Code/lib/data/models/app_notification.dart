enum NotificationType {
  repairTip,
  shopUpdate,
  community,
  milestone,
  reminder,
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.timestamp,
    this.isRead = false,
    this.targetGuideId,
    this.fromFirebase = false,
  });

  final String id;
  final String title;
  final String body;
  final NotificationType type;
  final DateTime timestamp;
  final bool isRead;
  final String? targetGuideId;
  final bool fromFirebase;

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      title: title,
      body: body,
      type: type,
      timestamp: timestamp,
      isRead: isRead ?? this.isRead,
      targetGuideId: targetGuideId,
      fromFirebase: fromFirebase,
    );
  }
}
