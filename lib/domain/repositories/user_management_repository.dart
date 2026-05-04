import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_profile.dart';

class UserManagementRepository {
  final SupabaseClient _supabaseClient;

  // Const untuk tabel, memudahkan perubahan ke depan
  static const String tableName = 'app_users';

  UserManagementRepository({SupabaseClient? supabaseClient})
    : _supabaseClient = supabaseClient ?? Supabase.instance.client;

  /// Mengambil daftar semua user
  Future<List<UserProfile>> getUsers() async {
    try {
      final response = await _supabaseClient.from(tableName).select();
      return (response as List<dynamic>)
          .map((data) => UserProfile.fromJson(data as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Gagal mengambil daftar user: \${e.toString()}');
    }
  }

  /// Mengubah role dari seorang user
  Future<void> updateUserRole(String userId, String roleId) async {
    try {
      final response = await _supabaseClient.functions.invoke(
        'user-role-update',
        body: {'target_user_id': userId, 'new_role': roleId},
      );
      if (response.status != 200) {
        throw Exception(response.data['error'] ?? 'Unknown Error');
      }
    } catch (e) {
      throw Exception(
        'Gagal mengubah role user (Edge Function error): \${e.toString()}',
      );
    }
  }

  /// Mengubah status aktif/non-aktif user (soft disable)
  Future<void> toggleUserActive(String id, bool isActive) async {
    try {
      // In new schema context Edge function might be preferred, or directly via RLS update policy.
      // Assuming straightforward update works:
      await _supabaseClient
          .from(tableName)
          .update({'status': isActive ? 'aktif' : 'nonaktif'})
          .eq('id_user', id);
    } catch (e) {
      throw Exception('Gagal memperbarui status user: \${e.toString()}');
    }
  }
}
