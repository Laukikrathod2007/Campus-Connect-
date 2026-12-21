class NotificationEntity {
  final String id;
  final String userId;
  final String title;
  final String body;
  final String? type;
  final String? referenceId;
  final String? referenceType;
  final bool isRead;
  final DateTime createdAt;

  NotificationEntity({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    this.type,
    this.referenceId,
    this.referenceType,
    this.isRead = false,
    required this.createdAt,
  });
}

class AnnouncementEntity {
  final String id;
  final String clubId;
  final String? authorId;
  final String title;
  final String content;
  final String priority; // 'low', 'normal', 'high'
  final DateTime createdAt;

  AnnouncementEntity({
    required this.id,
    required this.clubId,
    this.authorId,
    required this.title,
    required this.content,
    this.priority = 'normal',
    required this.createdAt,
  });
}
