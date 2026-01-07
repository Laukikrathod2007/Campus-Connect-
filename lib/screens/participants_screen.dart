import 'package:flutter/material.dart';

class ParticipantsScreen extends StatelessWidget {
  final String title;

  const ParticipantsScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          _ParticipantTile(name: 'Alice Johnson'),
          _ParticipantTile(name: 'Bob Smith'),
          _ParticipantTile(name: 'Charlie Brown'),
        ],
      ),
    );
  }
}

class _ParticipantTile extends StatelessWidget {
  final String name;

  const _ParticipantTile({required this.name});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(child: Text(name[0])),
        title: Text(name),
      ),
    );
  }
}
