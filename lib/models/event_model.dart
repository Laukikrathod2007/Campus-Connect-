class EventModel {
  final String id;
  final String title;
  final String date;
  final String location;
  final String description;

  EventModel({
    required this.id,
    required this.title,
    required this.date,
    required this.location,
    required this.description,
  });

  factory EventModel.fromMap(Map<String, dynamic> map, String id) {
    return EventModel(
      id: id,
      title: map['title'],
      date: map['date'],
      location: map['location'],
      description: map['description'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'date': date,
      'location': location,
      'description': description,
    };
  }
}
