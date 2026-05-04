import 'package:supabase_flutter/supabase_flutter.dart';

class AuthRepository {
  final SupabaseClient _supabaseClient;

  AuthRepository({SupabaseClient? supabaseClient})
    : _supabaseClient = supabaseClient ?? Supabase.instance.client;

  /// Mengembalikan [Session] jika berhasil sign in. Throws error/Exception jika gagal.
  Future<Session?> signInWithEmailPassword(
    String email,
    String password,
  ) async {
    try {
      final AuthResponse response = await _supabaseClient.auth
          .signInWithPassword(email: email, password: password);
      return response.session;
    } catch (e) {
      rethrow;
    }
  }

  /// Logout user
  Future<void> signOut() async {
    await _supabaseClient.auth.signOut();
  }

  /// Mendapatkan role user dari tabel app_users atau dari metadata.
  Future<String> getUserRole(String userId) async {
    try {
      // Sesuai dengan instruksi, melalukan query tabel app_users
      final response = await _supabaseClient
          .from('app_users')
          .select('role')
          .eq('id_user', userId)
          .single();

      if (response['role'] != null) {
        return response['role'] as String;
      } else {
        throw Exception("Role tidak ditemukan untuk user ini.");
      }
    } catch (e) {
      throw Exception("Gagal mendapatkan role: ${e.toString()}");
    }
  }
}
