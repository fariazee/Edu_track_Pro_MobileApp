class AppUser {
  final String username;
  final bool isStaff;
  final bool isSuperuser;
  final String role;

  AppUser({
    required this.username,
    required this.isStaff,
    required this.isSuperuser,
    required this.role,
  });

  bool get isAnalyst => isStaff || isSuperuser;

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      username: json['username'] as String,
      isStaff: json['is_staff'] as bool? ?? false,
      isSuperuser: json['is_superuser'] as bool? ?? false,
      role: json['role'] as String? ?? 'student',
    );
  }

  Map<String, dynamic> toJson() => {
        'username': username,
        'is_staff': isStaff,
        'is_superuser': isSuperuser,
        'role': role,
      };
}
