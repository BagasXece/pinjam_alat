class UserProfile {
  final String id;
  final String email;
  final String role;
  final bool isActive;
  final String displayName;
  final String status;

  UserProfile({
    required this.id,
    required this.email,
    required this.role,
    required this.isActive,
    this.displayName = '',
    this.status = 'aktif',
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String? ?? json['id_user'] as String? ?? '',
      email: json['email'] as String? ?? '',
      role: json['role'] as String? ?? 'peminjam',
      displayName: json['display_name'] as String? ?? '',
      status: json['status'] as String? ?? 'aktif',
      isActive: (json['status'] as String? ?? 'aktif') == 'aktif',
    );
  }

  UserProfile copyWith({
    String? id,
    String? email,
    String? role,
    bool? isActive,
    String? displayName,
    String? status,
  }) {
    return UserProfile(
      id: id ?? this.id,
      email: email ?? this.email,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      displayName: displayName ?? this.displayName,
      status: status ?? this.status,
    );
  }
}
