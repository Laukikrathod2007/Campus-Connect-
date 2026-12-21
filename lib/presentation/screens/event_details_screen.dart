import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../core/theme/app_theme.dart';
import '../providers/event_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/shimmer_loading.dart';

class EventDetailsScreen extends ConsumerWidget {
  final String eventId;
  const EventDetailsScreen({super.key, required this.eventId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventAsync = ref.watch(eventDetailProvider(eventId));
    final registrationAsync = ref.watch(registrationStatusProvider(eventId));
    final userId = ref.watch(authStateProvider).value?.id;

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: eventAsync.when(
        data: (event) => CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 250,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                background: event.coverImageUrl != null
                    ? Image.network(event.coverImageUrl!, fit: BoxFit.cover)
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
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryBlue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            event.eventType ?? 'Event',
                            style: const TextStyle(
                              color: AppTheme.primaryBlue,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const Spacer(),
                        if (event.isRegistrationOpen)
                          const Text(
                            'Registration Open',
                            style: TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      event.title,
                      style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 24),
                    _buildIconLabel(Icons.access_time, 'Date & Time', 
                        '${event.startTime.day} ${_getMonth(event.startTime)} | ${_formatTime(event.startTime)}'),
                    const SizedBox(height: 16),
                    _buildIconLabel(Icons.location_on_outlined, 'Location', 
                        '${event.venue ?? 'Campus'}'),
                    const SizedBox(height: 32),
                    const Text(
                      'About Event',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      event.description ?? 'No description available.',
                      style: const TextStyle(fontSize: 15, color: AppTheme.textSecondary, height: 1.6),
                    ),
                    const SizedBox(height: 40),
                    registrationAsync.when(
                      data: (registration) {
                        if (registration != null) {
                          return _buildRegisteredState(registration);
                        }
                        return SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: () async {
                              if (userId == null) return;
                              await ref.read(eventRepositoryProvider).registerForEvent(event.id, userId);
                              ref.invalidate(registrationStatusProvider(event.id));
                            },
                            child: const Text('Register Now'),
                          ),
                        );
                      },
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (e, s) => const SizedBox(),
                    ),
                    const SizedBox(height: 40),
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

  Widget _buildIconLabel(IconData icon, String label, String value) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppTheme.primaryBlue, size: 20),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
            Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          ],
        ),
      ],
    );
  }

  Widget _buildRegisteredState(Map<String, dynamic> registration) {
    final qrData = registration['qr_code_hash'] ?? 'ERROR';
    final status = registration['status'] ?? 'registered';

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.primaryBlue.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.green),
              const SizedBox(width: 8),
              Text(
                'You are ${status.toUpperCase()}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.green),
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (status == 'registered') ...[
            const Text(
              'Present this QR at the venue for check-in',
              style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 16),
            QrImageView(
              data: qrData,
              version: QrVersions.auto,
              size: 200.0,
              foregroundColor: AppTheme.textPrimary,
            ),
          ] else if (status == 'attended') ...[
            const Icon(Icons.celebration, size: 48, color: Colors.orange),
            const SizedBox(height: 16),
            const Text('Thanks for attending!'),
          ],
        ],
      ),
    );
  }

  String _getMonth(DateTime date) {
    const months = ['JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'];
    return months[date.month - 1];
  }

  String _formatTime(DateTime date) {
    final hour = date.hour > 12 ? date.hour - 12 : date.hour;
    final period = date.hour >= 12 ? 'PM' : 'AM';
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour:$minute $period';
  }
}
