import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/peminjaman.dart';class PeminjamanAdminRepository {
  final SupabaseClient _supabaseClient;
  static const String tableName = 'peminjaman';  PeminjamanAdminRepository({SupabaseClient? supabaseClient})
    : _supabaseClient = supabaseClient ?? Supabase.instance.client;  Future<List<Peminjaman>> getSemuaPeminjaman() async {
    try {
      // Mengambil data peminjaman digabung (join) dengan Alat dan Profiles
      // Sesuai dengan spesifikasi REST Supabase
      final response = await _supabaseClient
          .from(tableName)
          .select('*, alat(nama_alat), profiles(email)');
      return (response as List<dynamic>)
          .map((data) => Peminjaman.fromJson(data as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Gagal mengambil daftar peminjaman: \${e.toString()}');
    }
  }  Future<void> gantiStatusAdministratif(String id, String status) async {
    try {
      await _supabaseClient
          .from(tableName)
          .update({'status': status})
          .eq('id', id);
    } catch (e) {
      throw Exception('Gagal memperbarui status: \${e.toString()}');
    }
  }
}
