class UserProfile {
  final String id;
  final String email;
  final String role;
  final bool isActive;  UserProfile({
    required this.id,
    required this.email,
    required this.role,
    required this.isActive,
  });  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String? ?? json['user_id'] as String? ?? '',
      email: json['email'] as String? ?? '',
      role: json['role'] as String? ?? 'peminjam',
      isActive: json['is_active'] as bool? ?? true,
    );
  }  UserProfile copyWith({
    String? id,
    String? email,
    String? role,
    bool? isActive,
  }) {
    return UserProfile(
      id: id ?? this.id,
      email: email ?? this.email,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
    );
  }
}
