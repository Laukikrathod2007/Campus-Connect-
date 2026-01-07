import 'package:flutter/material.dart';

class EventManagerScreen extends StatelessWidget {
  const EventManagerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Events')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          _ManagedEvent(title: 'Hackathon'),
          _ManagedEvent(title: 'Workshop'),
        ],
      ),
    );
  }
}

class _ManagedEvent extends StatelessWidget {
  final String title;

  const _ManagedEvent({required this.title});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(title),
        trailing: Icon(Icons.arrow_forward_ios, size: 16),
      ),
    );
  }
}
