import 'package:supabase_flutter/supabase_flutter.dart';

class ClubApplicationModel {
  final String id;
  final String userId;
  final String clubName;
  final String category;
  final String facultyCoordinator;
  final String motivation;
  final String status;
  final DateTime createdAt;

  ClubApplicationModel({
    required this.id,
    required this.userId,
    required this.clubName,
    required this.category,
    required this.facultyCoordinator,
    required this.motivation,
    this.status = 'pending',
    required this.createdAt,
  });

  factory ClubApplicationModel.fromJson(Map<String, dynamic> json) {
    return ClubApplicationModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      clubName: json['club_name'] as String,
      category: json['category'] as String,
      facultyCoordinator: json['faculty_coordinator'] as String,
      motivation: json['motivation'] as String,
      status: json['status'] as String? ?? 'pending',
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at'] as String) 
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'club_name': clubName,
      'category': category,
      'faculty_coordinator': facultyCoordinator,
      'motivation': motivation,
      'status': status,
    };
  }
}
