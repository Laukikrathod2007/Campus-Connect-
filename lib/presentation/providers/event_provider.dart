import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/config/supabase_config.dart';
import '../../data/repositories/event_repository.dart';
import '../../data/models/event_model.dart';

final eventRepositoryProvider = Provider<EventRepository>((ref) {
  return EventRepository(SupabaseConfig.client);
});

final eventsListProvider = FutureProvider.family<List<EventModel>, EventFilters>(
  (ref, filters) async {
    final repo = ref.watch(eventRepositoryProvider);
    return repo.getEvents(
      clubId: filters.clubId,
      upcomingOnly: filters.upcomingOnly,
    );
  },
);

final eventDetailProvider = FutureProvider.family<EventModel, String>(
  (ref, eventId) async {
    final repo = ref.watch(eventRepositoryProvider);
    return repo.getEventById(eventId);
  },
);

final userRegisteredEventsProvider = FutureProvider.family<List<EventModel>, String>(
  (ref, userId) async {
    final repo = ref.watch(eventRepositoryProvider);
    return repo.getUserRegisteredEvents(userId);
  },
);

final registrationStatusProvider = FutureProvider.family<Map<String, dynamic>?, String>(
  (ref, eventId) async {
    final repo = ref.watch(eventRepositoryProvider);
    final userId = SupabaseConfig.client.auth.currentUser?.id;
    if (userId == null) return null;
    return await repo.getRegistrationStatus(eventId, userId);
  },
);

final eventAttendeesProvider = FutureProvider.family<List<Map<String, dynamic>>, String>(
  (ref, eventId) async {
    final repo = ref.watch(eventRepositoryProvider);
    return repo.getEventAttendees(eventId);
  },
);

final checkInAttendeeProvider = FutureProvider.family<void, Map<String, String>>(
  (ref, data) async {
    final repo = ref.watch(eventRepositoryProvider);
    await repo.checkInAttendee(data['eventId']!, data['userId']!);
  },
);

class EventFilters {
  final String? clubId;
  final bool upcomingOnly;
  
  EventFilters({this.clubId, this.upcomingOnly = true});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EventFilters &&
          runtimeType == other.runtimeType &&
          clubId == other.clubId &&
          upcomingOnly == other.upcomingOnly;

  @override
  int get hashCode => clubId.hashCode ^ upcomingOnly.hashCode;
}
