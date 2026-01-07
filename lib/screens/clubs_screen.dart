import 'package:flutter/material.dart';
import 'club_details_screen.dart';

class ClubsScreen extends StatelessWidget {
  const ClubsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Clubs')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          children: const [
            _ClubCard(name: 'Tech Club', icon: Icons.lightbulb),
            _ClubCard(name: 'Sports Club', icon: Icons.sports_soccer),
            _ClubCard(name: 'Drama Club', icon: Icons.theater_comedy),
            _ClubCard(name: 'Photography', icon: Icons.camera_alt),
          ],
        ),
      ),
    );
  }
}

class _ClubCard extends StatelessWidget {
  final String name;
  final IconData icon;

  const _ClubCard({required this.name, required this.icon});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ClubDetailsScreen(clubName: name),
          ),
        );
      },
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 3,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: Colors.indigo),
            const SizedBox(height: 10),
            Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

