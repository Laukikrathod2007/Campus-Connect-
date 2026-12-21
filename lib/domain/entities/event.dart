class EventEntity {
  final String id;
  final String clubId;
  final String? organizerId;
  final String title;
  final String? description;
  final String? eventType;
  final String? location;
  final String? venue;
  final DateTime startTime;
  final DateTime endTime;
  final DateTime? registrationDeadline;
  final int? maxParticipants;
  final int currentParticipants;
  final String? coverImageUrl;
  final bool isRegistrationOpen;
  final bool requiresApproval;
  final List<String> tags;
  final DateTime createdAt;

  EventEntity({
    required this.id,
    required this.clubId,
    this.organizerId,
    required this.title,
    this.description,
    this.eventType,
    this.location,
    this.venue,
    required this.startTime,
    required this.endTime,
    this.registrationDeadline,
    this.maxParticipants,
    this.currentParticipants = 0,
    this.coverImageUrl,
    this.isRegistrationOpen = true,
    this.requiresApproval = false,
    this.tags = const [],
    required this.createdAt,
  });
}
