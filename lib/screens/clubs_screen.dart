import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../auth/auth_service.dart';
import 'club_details_screen.dart';

class ClubsScreen extends StatefulWidget {
  const ClubsScreen({super.key});

  @override
  State<ClubsScreen> createState() => _ClubsScreenState();
}

class _ClubsScreenState extends State<ClubsScreen> {
  String selectedFilter = 'Recommended';
  final filters = ['Recommended', 'Tech', 'Cultural', 'Sports'];
  final db = FirebaseFirestore.instance;
  final authService = AuthService();

  @override
  Widget build(BuildContext context) {
    final uid = authService.currentUser?.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Clubs',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Search Bar
            TextField(
              decoration: InputDecoration(
                hintText: 'Find clubs...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              onChanged: (value) {
                setState(() {}); // optional: implement search filter
              },
            ),
            const SizedBox(height: 12),

            // Filter Tabs
            SizedBox(
              height: 40,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: filters.length,
                itemBuilder: (context, index) {
                  final filter = filters[index];
                  final isSelected = filter == selectedFilter;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(filter),
                      selected: isSelected,
                      onSelected: (_) {
                        setState(() => selectedFilter = filter);
                      },
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),

            // Club List
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: db.collection('clubs').snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                  var clubs = snapshot.data!.docs;

                  // Filter by category
                  if (selectedFilter != 'Recommended') {
                    clubs = clubs.where((c) => c['category'] == selectedFilter).toList();
                  }

                  if (clubs.isEmpty) return const Text('No clubs found');

                  return ListView.builder(
                    itemCount: clubs.length,
                    itemBuilder: (context, index) {
                      final c = clubs[index];
                      final membersList = (c['members'] as List?) ?? [];
                      final members = membersList.length;
                      final isJoined = membersList.contains(uid);

                      return ClubCard(
                        clubId: c.id,
                        name: c['name'],
                        category: c['category'],
                        members: members,
                        gradientColors: [
                          Color(int.parse(c['gradientStart'])),
                          Color(int.parse(c['gradientEnd'])),
                        ],
                        isJoined: isJoined,
                        onJoinToggle: () async {
                          final clubRef = db.collection('clubs').doc(c.id);
                          if (isJoined) {
                            await clubRef.update({
                              'members': FieldValue.arrayRemove([uid])
                            });
                          } else {
                            await clubRef.update({
                              'members': FieldValue.arrayUnion([uid])
                            });
                          }
                        },
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ClubDetailsScreen(clubId: c.id),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------ CLUB CARD ------------------
class ClubCard extends StatelessWidget {
  final String clubId;
  final String name;
  final String category;
  final int members;
  final List<Color> gradientColors;
  final bool isJoined;
  final VoidCallback onJoinToggle;
  final VoidCallback onTap;

  const ClubCard({
    super.key,
    required this.clubId,
    required this.name,
    required this.category,
    required this.members,
    required this.gradientColors,
    required this.isJoined,
    required this.onJoinToggle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: gradientColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name,
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
            const SizedBox(height: 6),
            Text(category,
                style: const TextStyle(color: Colors.white70, fontSize: 14)),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('$members members',
                    style: const TextStyle(color: Colors.white70)),
                ElevatedButton(
                  onPressed: onJoinToggle,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(isJoined ? 'Leave' : 'Join',
                      style: const TextStyle(color: Colors.black87)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
