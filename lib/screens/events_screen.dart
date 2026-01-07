import 'package:flutter/material.dart';
import 'event_details_screen.dart';

class EventsScreen extends StatelessWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Events')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _EventCard(title: 'Hackathon', date: '12 Oct'),
          _EventCard(title: 'Workshop', date: '18 Oct'),
          _EventCard(title: 'Cultural Fest', date: '25 Oct'),
        ],
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  final String title;
  final String date;

  const _EventCard({
    required this.title,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: const Icon(Icons.event, color: Colors.indigo),
        title: Text(title),
        subtitle: Text(date),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => EventDetailsScreen(
                title: title,
                date: date,
                location: 'Main Auditorium',
              ),
            ),
          );
        },
      ),
    );
  }
}
