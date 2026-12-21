import '../../domain/entities/announcement_notification.dart';

class NotificationModel extends NotificationEntity {
  NotificationModel({
    required super.id,
    required super.userId,
    required super.title,
    required super.body,
    super.type,
    super.referenceId,
    super.referenceType,
    super.isRead,
    required super.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      type: json['type'] as String?,
      referenceId: json['reference_id'] as String?,
      referenceType: json['reference_type'] as String?,
      isRead: json['is_read'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'body': body,
      'type': type,
      'reference_id': referenceId,
      'reference_type': referenceType,
      'is_read': isRead,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class AnnouncementModel extends AnnouncementEntity {
  AnnouncementModel({
    required super.id,
    required super.clubId,
    super.authorId,
    required super.title,
    required super.content,
    super.priority,
    required super.createdAt,
  });

  factory AnnouncementModel.fromJson(Map<String, dynamic> json) {
    return AnnouncementModel(
      id: json['id'] as String,
      clubId: json['club_id'] as String,
      authorId: json['author_id'] as String?,
      title: json['title'] as String,
      content: json['content'] as String,
      priority: json['priority'] as String? ?? 'normal',
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'club_id': clubId,
      'author_id': authorId,
      'title': title,
      'content': content,
      'priority': priority,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
