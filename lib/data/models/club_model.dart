import '../../domain/entities/club.dart';

class ClubModel extends ClubEntity {
  ClubModel({
    required super.id,
    required super.name,
    super.description,
    super.category,
    super.level,
    super.department,
    super.facultyCoordinator,
    super.coordinatorId,
    super.coverImageUrl,
    super.logoUrl,
    super.memberCount = 0,
    super.establishedDate,
    super.contactEmail,
    super.socialLinks,
    super.status = 'approved',
    super.isActive = true,
    required super.createdAt,
  });

  factory ClubModel.fromJson(Map<String, dynamic> json) {
    return ClubModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      category: json['category'] as String?,
      level: json['level'] as String?,
      department: json['department'] as String?,
      facultyCoordinator: json['faculty_coordinator'] as String?,
      coordinatorId: json['coordinator_id'] as String?,
      coverImageUrl: json['cover_image_url'] as String?,
      logoUrl: json['logo_url'] as String?,
      memberCount: json['member_count'] as int? ?? 0,
      establishedDate: json['established_date'] != null 
          ? DateTime.parse(json['established_date']) 
          : null,
      contactEmail: json['contact_email'] as String?,
      socialLinks: json['social_links'] as Map<String, dynamic>?,
      status: json['status'] as String? ?? 'approved',
      isActive: json['is_active'] as bool? ?? true,
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category,
      'level': level,
      'department': department,
      'faculty_coordinator': facultyCoordinator,
      'coordinator_id': coordinatorId,
      'cover_image_url': coverImageUrl,
      'logo_url': logoUrl,
      'member_count': memberCount,
      'established_date': establishedDate?.toIso8601String(),
      'contact_email': contactEmail,
      'social_links': socialLinks,
      'status': status,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
