import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../auth/auth_service.dart';

class EventDetailsScreen extends StatefulWidget {
  final String eventId;

  const EventDetailsScreen({super.key, required this.eventId});

  @override
  State<EventDetailsScreen> createState() => _EventDetailsScreenState();
}

class _EventDetailsScreenState extends State<EventDetailsScreen> {
  final db = FirebaseFirestore.instance;
  final authService = AuthService();

  Map<String, dynamic>? eventData;
  bool isRegistered = false;

  @override
  void initState() {
    super.initState();
    _loadEvent();
  }

  Future<void> _loadEvent() async {
    final uid = authService.currentUser?.uid;
    if (uid == null) return;

    final doc = await db.collection('events').doc(widget.eventId).get();
    if (!doc.exists) return;

    final data = doc.data()!;
    final participants = (data['participants'] as List?) ?? [];

    setState(() {
      eventData = data;
      isRegistered = participants.contains(uid);
    });
  }

  Future<void> _toggleRegistration() async {
    final uid = authService.currentUser?.uid;
    if (uid == null) return;

    final ref = db.collection('events').doc(widget.eventId);

    if (isRegistered) {
      await ref.update({
        'participants': FieldValue.arrayRemove([uid]),
      });
    } else {
      await ref.update({
        'participants': FieldValue.arrayUnion([uid]),
      });
    }

    await _loadEvent();
  }

  @override
  Widget build(BuildContext context) {
    if (eventData == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final participants =
        (eventData!['participants'] as List?)?.length ?? 0;
    final maxParticipants = eventData!['maxParticipants'] ?? 200;
    final progress =
        maxParticipants == 0 ? 0.0 : participants / maxParticipants;

    return Scaffold(
      appBar: AppBar(
        title: Text(eventData!['title']),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner
            Container(
              height: 220,
              width: double.infinity,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: NetworkImage(
                    eventData!['bannerUrl'] ??
                        'https://images.unsplash.com/photo-1521737604893-d14cc237f11d',
                  ),
                  fit: BoxFit.cover,
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    eventData!['title'],
                    style: const TextStyle(
                        fontSize: 24, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 8),

                  Chip(
                    label: Text(eventData!['club'] ?? 'Club'),
                    backgroundColor: Colors.indigo.shade50,
                  ),

                  const SizedBox(height: 16),

                  // Registration Progress
                  const Text(
                    'Registration Status',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress.clamp(0.0, 1.0),
                      minHeight: 8,
                      backgroundColor: Colors.grey.shade300,
                      color: Colors.indigo,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$participants / $maxParticipants Filled',
                    style: const TextStyle(color: Colors.grey),
                  ),

                  const SizedBox(height: 24),

                  _InfoCard(
                    icon: Icons.calendar_today,
                    title: 'Date & Time',
                    subtitle: eventData!['date'],
                  ),
                  _InfoCard(
                    icon: Icons.location_on,
                    title: 'Location',
                    subtitle: eventData!['location'],
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    'About Event',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(eventData!['description'] ?? ''),
                ],
              ),
            ),
          ],
        ),
      ),

      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          height: 50,
          child: ElevatedButton(
            onPressed: _toggleRegistration,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.indigo,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              isRegistered ? 'Cancel Registration' : 'Register',
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _InfoCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(icon, color: Colors.indigo),
        title: Text(title),
        subtitle: Text(subtitle),
      ),
    );
  }
}
