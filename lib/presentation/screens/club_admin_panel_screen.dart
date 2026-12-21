import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../providers/club_provider.dart';
import '../providers/event_provider.dart';
import 'create_event_screen.dart';

class ClubAdminPanelScreen extends ConsumerStatefulWidget {
  final String clubId;
  final String clubName;

  const ClubAdminPanelScreen({
    super.key, 
    required this.clubId, 
    required this.clubName
  });

  @override
  ConsumerState<ClubAdminPanelScreen> createState() => _ClubAdminPanelScreenState();
}

class _ClubAdminPanelScreenState extends ConsumerState<ClubAdminPanelScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        title: Text('${widget.clubName} Admin', style: const TextStyle(fontWeight: FontWeight.bold)),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.primaryBlue,
          unselectedLabelColor: AppTheme.textSecondary,
          indicatorColor: AppTheme.primaryBlue,
          tabs: const [
            Tab(icon: Icon(Icons.people), text: 'Members'),
            Tab(icon: Icon(Icons.event), text: 'Events & Tracking'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildMembersTab(),
          _buildEventsTab(),
        ],
      ),
    );
  }

  Widget _buildMembersTab() {
    final membersAsync = ref.watch(clubMembersProvider(widget.clubId));

    return membersAsync.when(
      data: (members) {
        if (members.isEmpty) {
          return const Center(child: Text('No members yet.', style: TextStyle(color: AppTheme.textSecondary)));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: members.length,
          itemBuilder: (context, index) {
            final memberObj = members[index];
            final user = memberObj['users'];
            final role = memberObj['role'] ?? 'member';
            
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              color: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppTheme.primaryBlue.withOpacity(0.1),
                  child: const Icon(Icons.person, color: AppTheme.primaryBlue),
                ),
                title: Text(user['full_name'] ?? 'Unknown User', style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${user['department'] ?? 'No Dept'} • ${user['email']}'),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: role == 'admin' ? Colors.red.withOpacity(0.1) : Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    role.toUpperCase(),
                    style: TextStyle(
                      color: role == 'admin' ? Colors.red : Colors.green,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) => Center(child: Text('Error: $e')),
    );
  }

  Widget _buildEventsTab() {
    final eventsAsync = ref.watch(eventsListProvider(EventFilters(clubId: widget.clubId, upcomingOnly: false)));

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: eventsAsync.when(
        data: (events) {
          if (events.isEmpty) {
            return const Center(child: Text('No events created.', style: TextStyle(color: AppTheme.textSecondary)));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: events.length,
            itemBuilder: (context, index) {
              final event = events[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                color: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ExpansionTile(
                  leading: const Icon(Icons.event_available, color: AppTheme.primaryBlue),
                  title: Text(event.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${event.startTime.day}/${event.startTime.month}/${event.startTime.year}'),
                  children: [
                    _EventAttendeesTracker(eventId: event.id),
                  ],
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error: $e')),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CreateEventScreen(clubId: widget.clubId),
            ),
          );
        },
        backgroundColor: AppTheme.primaryBlue,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Create Event', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }
}

class _EventAttendeesTracker extends ConsumerWidget {
  final String eventId;

  const _EventAttendeesTracker({required this.eventId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final attendeesAsync = ref.watch(eventAttendeesProvider(eventId));

    return attendeesAsync.when(
      data: (attendees) {
        if (attendees.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text('No registrations for this event yet.', style: TextStyle(color: AppTheme.textSecondary)),
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: attendees.length,
          itemBuilder: (context, index) {
            final attendee = attendees[index];
            final user = attendee['users'];
            final status = attendee['status']; // 'registered' or 'attended'
            final isAttended = status == 'attended';

            return ListTile(
              leading: Icon(
                isAttended ? Icons.check_circle : Icons.radio_button_unchecked,
                color: isAttended ? Colors.green : Colors.grey,
              ),
              title: Text(user['full_name'] ?? 'Unknown', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
              subtitle: Text(user['roll_number'] ?? 'No Roll No', style: const TextStyle(fontSize: 12)),
              trailing: isAttended
                  ? const Text('Checked In', style: TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.bold))
                  : ElevatedButton(
                      onPressed: () async {
                        try {
                          await ref.read(checkInAttendeeProvider({'eventId': eventId, 'userId': user['id']}).future);
                          ref.invalidate(eventAttendeesProvider(eventId));
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Checked in successfully'), backgroundColor: Colors.green));
                          }
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                        textStyle: const TextStyle(fontSize: 11),
                      ),
                      child: const Text('Check In'),
                    ),
            );
          },
        );
      },
      loading: () => const Padding(
        padding: EdgeInsets.all(16.0),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, s) => Padding(
        padding: const EdgeInsets.all(16.0),
        child: Text('Error: $e'),
      ),
    );
  }
}
