import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/config/supabase_config.dart';
import '../../data/repositories/notification_announcement_repo.dart';
import '../../data/models/announcement_notification_model.dart';
import 'auth_provider.dart';

final notificationRepoProvider = Provider<NotificationRepository>((ref) {
  return NotificationRepository(SupabaseConfig.client);
});

final announcementRepoProvider = Provider<AnnouncementRepository>((ref) {
  return AnnouncementRepository(SupabaseConfig.client);
});

final notificationStreamProvider = StreamProvider<List<NotificationModel>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value([]);
  
  final repo = ref.watch(notificationRepoProvider);
  return repo.getNotificationStream(user.id);
});

final unreadNotificationCountProvider = Provider<int>((ref) {
  final notifications = ref.watch(notificationStreamProvider).value ?? [];
  return notifications.where((n) => !n.isRead).length;
});

final announcementListProvider = FutureProvider.family<List<AnnouncementModel>, String>((ref, clubId) async {
  final repo = ref.watch(announcementRepoProvider);
  return await repo.getAnnouncements(clubId);
});
