import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../providers/club_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/shimmer_loading.dart';

class ClubDetailsScreen extends ConsumerWidget {
  final String clubId;
  const ClubDetailsScreen({super.key, required this.clubId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clubAsync = ref.watch(clubDetailProvider(clubId));
    final isMemberAsync = ref.watch(isMemberProvider(clubId));

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: clubAsync.when(
        data: (club) => CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 250,
              pinned: true,
              backgroundColor: AppTheme.primaryBlue,
              flexibleSpace: FlexibleSpaceBar(
                background: club.coverImageUrl != null
                    ? Image.network(club.coverImageUrl!, fit: BoxFit.cover)
                    : Container(color: AppTheme.primaryBlue.withOpacity(0.2)),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10),
                            ],
                          ),
                          child: club.logoUrl != null
                              ? Image.network(club.logoUrl!)
                              : const Icon(Icons.group, size: 40, color: AppTheme.primaryBlue),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                club.name,
                                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                club.category ?? 'Club',
                                style: const TextStyle(color: AppTheme.primaryBlue, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'About',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      club.description ?? 'No description available.',
                      style: const TextStyle(fontSize: 15, color: AppTheme.textSecondary, height: 1.6),
                    ),
                    const SizedBox(height: 32),
                    _buildStatRow(club),
                    const SizedBox(height: 40),
                    isMemberAsync.when(
                      data: (isMember) => SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: () async {
                             final repo = ref.read(clubRepositoryProvider);
                             final userId = ref.read(authStateProvider).value?.id;
                             if (userId == null) return;
                             
                             if (isMember) {
                               await repo.leaveClub(club.id, userId);
                             } else {
                               await repo.joinClub(club.id, userId);
                             }
                             ref.invalidate(isMemberProvider(club.id));
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isMember ? Colors.white : AppTheme.primaryBlue,
                            foregroundColor: isMember ? AppTheme.primaryBlue : Colors.white,
                            side: isMember ? const BorderSide(color: AppTheme.primaryBlue) : null,
                          ),
                          child: Text(isMember ? 'Leave Club' : 'Join Club'),
                        ),
                      ),
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (e, s) => const SizedBox(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildStatRow(club) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildStat(Icons.people_outline, 'Members', club.memberCount.toString()),
        _buildStat(Icons.calendar_today_outlined, 'Est.', club.establishedDate?.year.toString() ?? 'N/A'),
        _buildStat(Icons.email_outlined, 'Contact', 'Email'),
      ],
    );
  }

  Widget _buildStat(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: AppTheme.primaryBlue, size: 24),
        const SizedBox(height: 8),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
      ],
    );
  }
}
