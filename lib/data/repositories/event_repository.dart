import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/event_model.dart';

class EventRepository {
  final SupabaseClient _supabase;
  
  EventRepository(this._supabase);
  
  // Get all events
  Future<List<EventModel>> getEvents({
    String? clubId,
    bool upcomingOnly = true,
    int limit = 20,
    int offset = 0,
  }) async {
    PostgrestFilterBuilder<List<Map<String, dynamic>>> query = _supabase
        .from('events')
        .select();
    
    if (clubId != null) {
      query = query.eq('club_id', clubId);
    }
    
    if (upcomingOnly) {
      query = query.gte('start_time', DateTime.now().toIso8601String());
    }
    
    final response = await query
        .order('start_time', ascending: true)
        .range(offset, offset + limit - 1);
    return response.map((json) => EventModel.fromJson(json)).toList();
  }

  // Get events registered by a user
  Future<List<EventModel>> getUserRegisteredEvents(String userId) async {
    final response = await _supabase
        .from('event_registrations')
        .select('events(*)')
        .eq('user_id', userId);
        
    return response
        .map<EventModel>((row) => EventModel.fromJson(row['events']))
        .toList();
  }
  
  // Get event details
  Future<EventModel> getEventById(String eventId) async {
    final response = await _supabase
        .from('events')
        .select()
        .eq('id', eventId)
        .single();
    
    return EventModel.fromJson(response);
  }
  
  // Register for event
  Future<void> registerForEvent(String eventId, String userId) async {
    await _supabase.from('event_registrations').insert({
      'event_id': eventId,
      'user_id': userId,
      'status': 'registered',
      'qr_code_hash': '${eventId}_${userId}_${DateTime.now().millisecondsSinceEpoch}',
    });
  }
  
  // Check-in (for coordinators)
  Future<void> checkInAttendee(String eventId, String userId) async {
    await _supabase.from('event_registrations')
        .update({'status': 'attended', 'checked_in_at': DateTime.now().toIso8601String()})
        .match({'event_id': eventId, 'user_id': userId});
  }
  
  // Get registration status
  Future<Map<String, dynamic>?> getRegistrationStatus(String eventId, String userId) async {
    return await _supabase
        .from('event_registrations')
        .select()
        .eq('event_id', eventId)
        .eq('user_id', userId)
        .maybeSingle();
  }
  
  // Create event (coordinator only)
  Future<EventModel> createEvent(EventModel event) async {
    final response = await _supabase
        .from('events')
        .insert(event.toJson())
        .select()
        .single();
    
    return EventModel.fromJson(response);
  }

  // Get event attendees
  Future<List<Map<String, dynamic>>> getEventAttendees(String eventId) async {
    final response = await _supabase
        .from('event_registrations')
        .select('status, checked_in_at, users(id, full_name, email, roll_number)')
        .eq('event_id', eventId)
        .order('created_at', ascending: true);
        
    return List<Map<String, dynamic>>.from(response);
  }
}
