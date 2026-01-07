import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../screens/create_event_screen.dart';
import '../screens/event_manager_screen.dart';
import '../main.dart'; // for CurrentUser singleton

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final db = FirebaseFirestore.instance;
    final role = CurrentUser.data?['role'] ?? 'student';

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Campus Connect',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: CircleAvatar(
              backgroundImage: NetworkImage('https://i.pravatar.cc/150'),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Dashboard',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // ---------------- STATS CARDS ----------------
            StreamBuilder<QuerySnapshot>(
              stream: db.collection('clubs').snapshots(),
              builder: (context, clubSnapshot) {
                final clubCount = clubSnapshot.hasData
                    ? clubSnapshot.data!.docs.length.toString()
                    : '0';

                return StreamBuilder<QuerySnapshot>(
                  stream: db.collection('events').snapshots(),
                  builder: (context, eventSnapshot) {
                    final eventCount = eventSnapshot.hasData
                        ? eventSnapshot.data!.docs.length.toString()
                        : '0';

                    return Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            title: 'Clubs',
                            value: clubCount,
                            icon: Icons.groups,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StatCard(
                            title: 'Events',
                            value: eventCount,
                            icon: Icons.event,
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),

            const SizedBox(height: 24),
            const Text(
              'Upcoming Events',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            // ---------------- UPCOMING EVENTS ----------------
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: db.collection('events')
                    .orderBy('date', descending: false)
                    .limit(5)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final events = snapshot.data!.docs;
                  if (events.isEmpty) {
                    return const Center(
                      child: Text('No upcoming events'),
                    );
                  }

                  return ListView.builder(
                    itemCount: events.length,
                    itemBuilder: (context, index) {
                      final e = events[index];
                      final title = e.data().toString().contains('title') ? e['title'] : 'Untitled Event';
                      final location = e.data().toString().contains('location') ? e['location'] : 'No location';

                      return _EventTile(
                        title: title,
                        location: location,
                      );
                    },
                  );
                },
              ),
            ),

            // ---------------- COORDINATOR BUTTONS ----------------
            if (role == 'coordinator') ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.add),
                  label: const Text('Create Event'),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CreateEventScreen()),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.manage_accounts),
                  label: const Text('Manage Events'),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const EventManagerScreen()),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ------------------ STAT CARD ------------------
class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFF2563EB), size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

// ------------------ EVENT TILE ------------------
class _EventTile extends StatelessWidget {
  final String title;
  final String location;

  const _EventTile({
    required this.title,
    required this.location,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: Color(0xFFEFF6FF),
          child: Icon(Icons.event, color: Color(0xFF2563EB)),
        ),
        title: Text(title),
        subtitle: Text(location),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {},
      ),
    );
  }
}
