class AuditLog {
  final String id;
  final String userId; // User yang bikin aksi
  final String userRole; // Jabatan ketika aksi
  final String actionType; // CREATE, UPDATE, DELETE, LOGIN, dll.
  final String entityType; // alat, peminjaman, kategori, sistem
  final String entityId; // Id entitas subjek mutasi
  final DateTime timestamp;
  final Map<String, dynamic>? metadata;  AuditLog({
    required this.id,
    required this.userId,
    required this.userRole,
    required this.actionType,
    required this.entityType,
    this.entityId = '',
    required this.timestamp,
    this.metadata,
  });  factory AuditLog.fromJson(Map<String, dynamic> json) {
    return AuditLog(
      id: json['id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      userRole: json['user_role'] as String? ?? '',
      actionType: json['action_type'] as String? ?? '',
      entityType: json['entity_type'] as String? ?? '',
      entityId: json['entity_id'] as String? ?? '',
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'])
          : DateTime.now(),
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'user_role': userRole,
      'action_type': actionType,
      'entity_type': entityType,
      'entity_id': entityId,
      'metadata': metadata,
    };
  }
}
