import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/config/supabase_config.dart';
import '../../data/repositories/club_repository.dart';
import '../../data/models/club_model.dart';

final clubRepositoryProvider = Provider<ClubRepository>((ref) {
  return ClubRepository(SupabaseConfig.client);
});

final clubsListProvider = FutureProvider.family<List<ClubModel>, ClubFilters>(
  (ref, filters) async {
    final repo = ref.watch(clubRepositoryProvider);
    return repo.getClubs(
      category: filters.category,
      searchQuery: filters.searchQuery,
    );
  },
);

final clubDetailProvider = FutureProvider.family<ClubModel, String>(
  (ref, clubId) async {
    final repo = ref.watch(clubRepositoryProvider);
    return repo.getClubById(clubId);
  },
);

final userClubsProvider = FutureProvider.family<List<ClubModel>, String>(
  (ref, userId) async {
    final repo = ref.watch(clubRepositoryProvider);
    return repo.getUserClubs(userId);
  },
);

final isMemberProvider = FutureProvider.family<bool, String>((ref, clubId) async {
  final repo = ref.watch(clubRepositoryProvider);
  final userId = SupabaseConfig.client.auth.currentUser?.id;
  if (userId == null) return false;
  return await repo.isUserMember(clubId, userId);
});

final clubMembersProvider = FutureProvider.family<List<Map<String, dynamic>>, String>(
  (ref, clubId) async {
    final repo = ref.watch(clubRepositoryProvider);
    return repo.getClubMembers(clubId);
  },
);

class ClubFilters {
  final String? category;
  final String? searchQuery;
  
  ClubFilters({this.category, this.searchQuery});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ClubFilters &&
          runtimeType == other.runtimeType &&
          category == other.category &&
          searchQuery == other.searchQuery;

  @override
  int get hashCode => category.hashCode ^ searchQuery.hashCode;
}
