import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/config/supabase_config.dart';
import '../../data/repositories/club_application_repository.dart';
import '../../data/models/club_application_model.dart';
import 'auth_provider.dart';

final clubApplicationRepositoryProvider = Provider<ClubApplicationRepository>((ref) {
  return ClubApplicationRepository(SupabaseConfig.client);
});

final userClubApplicationsProvider = FutureProvider.family<List<ClubApplicationModel>, String>(
  (ref, userId) async {
    final repo = ref.watch(clubApplicationRepositoryProvider);
    return repo.getUserApplications(userId);
  },
);

final submitApplicationProvider = FutureProvider.family<void, Map<String, String>>(
  (ref, data) async {
    final repo = ref.watch(clubApplicationRepositoryProvider);
    final userId = SupabaseConfig.client.auth.currentUser?.id;
    if (userId == null) throw Exception('User not logged in');

    await repo.submitApplication(
      userId: userId,
      clubName: data['clubName']!,
      category: data['category']!,
      facultyCoordinator: data['facultyCoordinator']!,
      motivation: data['motivation']!,
    );
  },
);

final pendingApplicationsProvider = FutureProvider<List<ClubApplicationModel>>(
  (ref) async {
    final repo = ref.watch(clubApplicationRepositoryProvider);
    return repo.getPendingApplications();
  },
);

final approveApplicationProvider = FutureProvider.family<void, ClubApplicationModel>(
  (ref, application) async {
    final repo = ref.watch(clubApplicationRepositoryProvider);
    await repo.approveApplication(application);
  },
);

final rejectApplicationProvider = FutureProvider.family<void, ClubApplicationModel>(
  (ref, application) async {
    final repo = ref.watch(clubApplicationRepositoryProvider);
    await repo.rejectApplication(application);
  },
);
