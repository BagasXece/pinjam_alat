import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';class AuditService {
  final SupabaseClient _supabaseClient;
  static const String tableName = 'audit_logs';  AuditService({SupabaseClient? supabaseClient})
    : _supabaseClient = supabaseClient ?? Supabase.instance.client;  /// Fire-and-Forget observer. Never throws to the caller screen, fails silently to avoid interrupting UX.
  Future<void> logAction({
    required String actionType,
    required String entityType,
    String entityId = '',
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final user = _supabaseClient.auth.currentUser;
      if (user == null) return;      // Get role dari user session profile.
      final profile = await _supabaseClient
          .from('profiles')
          .select('role')
          .eq('id', user.id)
          .single();      final String role = profile['role'] as String? ?? 'unknown';      final dataToInsert = {
        'user_id': user.id,
        'user_role': role,
        'action_type': actionType,
        'entity_type': entityType,
        'entity_id': entityId,
        if (metadata != null) 'metadata': metadata,
        // timestamp biarkan diisi Supabase now()
      };      await _supabaseClient.from(tableName).insert(dataToInsert);      if (kDebugMode) {
        print("Audit [\$actionType: \$entityType] Success");
      }
    } catch (e) {
      if (kDebugMode) {
        print("FATAL Audit Log failed: \${e.toString()}");
      }
    }
  }  /// Khusus untuk Admin dashboard view
  Future<List<dynamic>> getLogs({int limit = 100}) async {
    try {
      final response = await _supabaseClient
          .from(tableName)
          .select('*, profiles(email)')
          .order('timestamp', ascending: false)
          .limit(limit);
      return response;
    } catch (e) {
      throw Exception('Gagal mengambil audit log: \${e.toString()}');
    }
  }
}
