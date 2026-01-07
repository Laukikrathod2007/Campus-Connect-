import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../auth/auth_service.dart';
import 'participants_screen.dart';

class ClubDetailsScreen extends StatefulWidget {
  final String clubId;

  const ClubDetailsScreen({super.key, required this.clubId});

  @override
  State<ClubDetailsScreen> createState() => _ClubDetailsScreenState();
}

class _ClubDetailsScreenState extends State<ClubDetailsScreen> {
  final db = FirebaseFirestore.instance;
  final authService = AuthService();
  bool isMember = false;
  Map<String, dynamic>? clubData;

  @override
  void initState() {
    super.initState();
    _loadClub();
  }

  Future<void> _loadClub() async {
    final doc = await db.collection('clubs').doc(widget.clubId).get();
    final uid = authService.currentUser?.uid;
    if (doc.exists) {
      setState(() {
        clubData = doc.data();
        final members = (clubData!['members'] as List?) ?? [];
        isMember = uid != null && members.contains(uid);
      });
    }
  }

  Future<void> _toggleJoin() async {
    final uid = authService.currentUser?.uid;
    if (uid == null) return;
    final clubRef = db.collection('clubs').doc(widget.clubId);
    final members = (clubData!['members'] as List?) ?? [];

    if (isMember) {
      await clubRef.update({'members': FieldValue.arrayRemove([uid])});
    } else {
      await clubRef.update({'members': FieldValue.arrayUnion([uid])});
    }

    setState(() => isMember = !isMember);
    _loadClub();
  }

  @override
  Widget build(BuildContext context) {
    if (clubData == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final members = (clubData!['members'] as List?) ?? [];

    return Scaffold(
      body: Column(
        children: [
          // Banner
          Stack(
            children: [
              Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: NetworkImage(clubData!['bannerUrl'] ??
                        'https://images.unsplash.com/photo-1503676260728-1c00da094a0b'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Positioned(
                top: 40,
                left: 16,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              if (authService.currentUser != null)
                Positioned(
                  bottom: 16,
                  right: 16,
                  child: ElevatedButton(
                    onPressed: _toggleJoin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigo,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(isMember ? 'Leave Club' : 'Join Club'),
                  ),
                ),
            ],
          ),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: ListView(
                children: [
                  Text(
                    clubData!['name'],
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    clubData!['category'] ?? '',
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    clubData!['description'] ?? '',
                  ),
                  const SizedBox(height: 16),

                  // Members
                  Row(
                    children: [
                      ...List.generate(
                        members.length > 3 ? 3 : members.length,
                        (index) => Padding(
                          padding: const EdgeInsets.only(right: 4),
                          child: CircleAvatar(
                            backgroundImage: NetworkImage(
                              'https://i.pravatar.cc/150?img=${index + 1}',
                            ),
                          ),
                        ),
                      ),
                      if (members.length > 3)
                        Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: Text('+${members.length - 3} members',
                              style: const TextStyle(color: Colors.grey)),
                        ),
                      const Spacer(),
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ParticipantsScreen(
                                  title: '${clubData!['name']} Members'),
                            ),
                          );
                        },
                        child: const Text('View All'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Upcoming Events
                  const Text(
                    'Upcoming Events',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),

                  StreamBuilder<QuerySnapshot>(
                    stream: db
                        .collection('events')
                        .where('clubId', isEqualTo: widget.clubId)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) return const CircularProgressIndicator();
                      final events = snapshot.data!.docs;
                      if (events.isEmpty) return const Text('No upcoming events');
                      return Column(
                        children: events.map((e) {
                          final data = e.data() as Map<String, dynamic>;
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                            child: ListTile(
                              leading: const Icon(Icons.event, color: Colors.indigo),
                              title: Text(data['title']),
                              subtitle: Text('${data['date']} • ${data['time']} • ${data['location']}'),
                              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                              onTap: () {},
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
