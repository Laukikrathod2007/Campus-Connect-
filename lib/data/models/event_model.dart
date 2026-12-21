import '../../domain/entities/event.dart';

class EventModel extends EventEntity {
  EventModel({
    required super.id,
    required super.clubId,
    super.organizerId,
    required super.title,
    super.description,
    super.eventType,
    super.location,
    super.venue,
    required super.startTime,
    required super.endTime,
    super.registrationDeadline,
    super.maxParticipants,
    super.currentParticipants = 0,
    super.coverImageUrl,
    super.isRegistrationOpen = true,
    super.requiresApproval = false,
    super.tags = const [],
    required super.createdAt,
  });

  factory EventModel.fromJson(Map<String, dynamic> json) {
    return EventModel(
      id: json['id'] as String,
      clubId: json['club_id'] as String,
      organizerId: json['organizer_id'] as String?,
      title: json['title'] as String,
      description: json['description'] as String?,
      eventType: json['event_type'] as String?,
      location: json['location'] as String?,
      venue: json['venue'] as String?,
      startTime: DateTime.parse(json['start_time']),
      endTime: DateTime.parse(json['end_time']),
      registrationDeadline: json['registration_deadline'] != null 
          ? DateTime.parse(json['registration_deadline']) 
          : null,
      maxParticipants: json['max_participants'] as int?,
      currentParticipants: json['current_participants'] as int? ?? 0,
      coverImageUrl: json['cover_image_url'] as String?,
      isRegistrationOpen: json['is_registration_open'] as bool? ?? true,
      requiresApproval: json['requires_approval'] as bool? ?? false,
      tags: List<String>.from(json['tags'] ?? []),
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'club_id': clubId,
      'organizer_id': organizerId,
      'title': title,
      'description': description,
      'event_type': eventType,
      'location': location,
      'venue': venue,
      'start_time': startTime.toIso8601String(),
      'end_time': endTime.toIso8601String(),
      'registration_deadline': registrationDeadline?.toIso8601String(),
      'max_participants': maxParticipants,
      'current_participants': currentParticipants,
      'cover_image_url': coverImageUrl,
      'is_registration_open': isRegistrationOpen,
      'requires_approval': requiresApproval,
      'tags': tags,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
