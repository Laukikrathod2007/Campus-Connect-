class ClubEntity {
  final String id;
  final String name;
  final String? description;
  final String? category;
  final String? level;
  final String? department;
  final String? facultyCoordinator;
  final String? coordinatorId;
  final String? coverImageUrl;
  final String? logoUrl;
  final int memberCount;
  final DateTime? establishedDate;
  final String? contactEmail;
  final Map<String, dynamic>? socialLinks;
  final String status;
  final bool isActive;
  final DateTime createdAt;

  ClubEntity({
    required this.id,
    required this.name,
    this.description,
    this.category,
    this.level,
    this.department,
    this.facultyCoordinator,
    this.coordinatorId,
    this.coverImageUrl,
    this.logoUrl,
    this.memberCount = 0,
    this.establishedDate,
    this.contactEmail,
    this.socialLinks,
    this.status = 'approved',
    this.isActive = true,
    required this.createdAt,
  });
}
