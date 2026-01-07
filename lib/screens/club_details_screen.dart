import 'package:flutter/material.dart';
import '../utils/user_role.dart';
import 'participants_screen.dart';


class ClubDetailsScreen extends StatefulWidget {
  final String clubName;

  const ClubDetailsScreen({super.key, required this.clubName});

  @override
  State<ClubDetailsScreen> createState() => _ClubDetailsScreenState();
}

class _ClubDetailsScreenState extends State<ClubDetailsScreen> {
  bool isMember = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.clubName)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.clubName,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),
            const Text(
              'About Club',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'This club focuses on building skills, collaboration, and community engagement among students.',
            ),

            const SizedBox(height: 24),

            if (currentUserRole == UserRole.student)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    setState(() {
                      isMember = !isMember;
                    });
                  },
                  child: Text(isMember ? 'Leave Club' : 'Join Club'),
                ),
              ),

            const SizedBox(height: 16),

            ListTile(
              leading: const Icon(Icons.group),
              title: const Text('View Members'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ParticipantsScreen(
                      title: '${widget.clubName} Members',
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
