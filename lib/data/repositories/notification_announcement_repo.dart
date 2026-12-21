import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/announcement_notification_model.dart';

class NotificationRepository {
  final SupabaseClient _supabase;
  
  NotificationRepository(this._supabase);
  
  // Get all notifications for user
  Future<List<NotificationModel>> getNotifications(String userId) async {
    final response = await _supabase
        .from('notifications')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    
    return (response as List).map((json) => NotificationModel.fromJson(json)).toList();
  }
  
  // Real-time stream of notifications
  Stream<List<NotificationModel>> getNotificationStream(String userId) {
    return _supabase
        .from('notifications')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .map((list) => list.map((json) => NotificationModel.fromJson(json)).toList());
  }

  // Mark as read
  Future<void> markAsRead(String notificationId) async {
    await _supabase
        .from('notifications')
        .update({'is_read': true})
        .eq('id', notificationId);
  }
}

class AnnouncementRepository {
  final SupabaseClient _supabase;
  
  AnnouncementRepository(this._supabase);
  
  // Get all announcements for a club
  Future<List<AnnouncementModel>> getAnnouncements(String clubId) async {
    final response = await _supabase
        .from('announcements')
        .select()
        .eq('club_id', clubId)
        .order('created_at', ascending: false);
    
    return (response as List).map((json) => AnnouncementModel.fromJson(json)).toList();
  }
}
