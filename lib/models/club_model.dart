class ClubModel {
  final String id;
  final String name;
  final String description;

  ClubModel({
    required this.id,
    required this.name,
    required this.description,
  });

  factory ClubModel.fromMap(Map<String, dynamic> map, String id) {
    return ClubModel(
      id: id,
      name: map['name'],
      description: map['description'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
    };
  }
}
