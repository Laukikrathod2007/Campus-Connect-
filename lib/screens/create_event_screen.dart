import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CreateEventScreen extends StatefulWidget {
  const CreateEventScreen({super.key});

  @override
  State<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();

  final FirebaseFirestore db = FirebaseFirestore.instance;

  String? selectedClub;
  String eventType = 'Offline';
  DateTime? selectedDate;
  TimeOfDay? selectedTime;
  int maxParticipants = 50;
  bool isLoading = false;

  final clubs = ['Tech Club', 'Dance Club', 'Coding Club', 'Drama Club'];

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (date != null) setState(() => selectedDate = date);
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: selectedTime ?? TimeOfDay.now(),
    );
    if (time != null) setState(() => selectedTime = time);
  }

  Future<void> _createEvent() async {
    if (selectedClub == null ||
        _titleController.text.isEmpty ||
        selectedDate == null ||
        selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }

    setState(() => isLoading = true);

    final eventDateTime = DateTime(
      selectedDate!.year,
      selectedDate!.month,
      selectedDate!.day,
      selectedTime!.hour,
      selectedTime!.minute,
    );

    await db.collection('events').add({
      'title': _titleController.text.trim(),
      'location': _locationController.text.trim(),
      'description': _descriptionController.text.trim(),
      'club': selectedClub,
      'eventType': eventType,
      'date': Timestamp.fromDate(eventDateTime),
      'maxParticipants': maxParticipants,
      'participants': [],
      'createdAt': FieldValue.serverTimestamp(),
      'bannerUrl':
          'https://images.unsplash.com/photo-1521737604893-d14cc237f11d',
    });

    setState(() => isLoading = false);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Event')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<String>(
            value: selectedClub,
            decoration: const InputDecoration(
              labelText: 'Select Club',
              border: OutlineInputBorder(),
            ),
            items: clubs
                .map((club) =>
                    DropdownMenuItem(value: club, child: Text(club)))
                .toList(),
            onChanged: (val) => setState(() => selectedClub = val),
          ),
          const SizedBox(height: 16),

          TextField(
            controller: _titleController,
            decoration: const InputDecoration(
              labelText: 'Event Title',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),

          TextField(
            controller: _locationController,
            decoration: const InputDecoration(
              labelText: 'Location',
              prefixIcon: Icon(Icons.location_on),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: _pickDate,
                  child: AbsorbPointer(
                    child: TextField(
                      decoration: InputDecoration(
                        labelText: selectedDate == null
                            ? 'Select Date'
                            : '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: _pickTime,
                  child: AbsorbPointer(
                    child: TextField(
                      decoration: InputDecoration(
                        labelText: selectedTime == null
                            ? 'Select Time'
                            : selectedTime!.format(context),
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          TextField(
            controller: _descriptionController,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Description',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              const Text('Max Participants'),
              Expanded(
                child: Slider(
                  value: maxParticipants.toDouble(),
                  min: 10,
                  max: 500,
                  divisions: 49,
                  onChanged: (v) =>
                      setState(() => maxParticipants = v.toInt()),
                ),
              ),
              Text('$maxParticipants'),
            ],
          ),
          const SizedBox(height: 24),

          SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: isLoading ? null : _createEvent,
              child:
                  isLoading ? const CircularProgressIndicator() : const Text('Create Event'),
            ),
          ),
        ],
      ),
    );
  }
}
