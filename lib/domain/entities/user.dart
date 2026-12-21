class UserEntity {
  final String id;
  final String email;
  final String fullName;
  final String? phone;
  final String? department;
  final int? year;
  final String? rollNumber;
  final String role;
  final String? avatarUrl;
  final String? bio;
  final bool isVerified;
  final bool isActive;
  final DateTime createdAt;

  UserEntity({
    required this.id,
    required this.email,
    required this.fullName,
    this.phone,
    this.department,
    this.year,
    this.rollNumber,
    required this.role,
    this.avatarUrl,
    this.bio,
    this.isVerified = false,
    this.isActive = true,
    required this.createdAt,
  });
}
