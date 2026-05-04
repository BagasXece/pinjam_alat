class AuditLog {
  final String id;
  final String userId;
  final String userRole;
  final String actionType;
  final String entityType;
  final String entityId;
  final DateTime timestamp;
  final Map<String, dynamic>? metadata;

  AuditLog({
    required this.id,
    required this.userId,
    this.userRole = '',
    required this.actionType,
    required this.entityType,
    this.entityId = '',
    required this.timestamp,
    this.metadata,
  });

  factory AuditLog.fromJson(Map<String, dynamic> json) {
    return AuditLog(
      id: json['id_log'] as String? ?? json['id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      userRole: json['user_role'] as String? ?? '', // Often joined or omitted
      actionType:
          json['aksi'] as String? ?? json['action_type'] as String? ?? '',
      entityType:
          json['tabel_target'] as String? ??
          json['entity_type'] as String? ??
          '',
      entityId:
          json['baris_id'] as String? ?? json['entity_id'] as String? ?? '',
      timestamp: json['waktu'] != null
          ? DateTime.parse(json['waktu'])
          : json['timestamp'] != null
          ? DateTime.parse(json['timestamp'])
          : DateTime.now(),
      metadata:
          json['detail'] as Map<String, dynamic>? ??
          json['metadata'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'aksi': actionType,
      'tabel_target': entityType,
      'baris_id': entityId.isNotEmpty ? entityId : null,
      'detail': metadata ?? {},
    };
  }
}
