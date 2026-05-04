import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/peminjaman.dart';

class PeminjamanAdminRepository {
  final SupabaseClient _supabaseClient;
  static const String tableName = 'peminjaman';

  PeminjamanAdminRepository({SupabaseClient? supabaseClient})
    : _supabaseClient = supabaseClient ?? Supabase.instance.client;

  Future<List<Peminjaman>> getSemuaPeminjaman() async {
    try {
      // Use active loans view
      final response = await _supabaseClient
          .from('v_peminjaman_aktif_detail')
          .select()
          .order('tanggal_pengajuan', ascending: false);

      return (response as List<dynamic>)
          .map((data) => Peminjaman.fromJson(data as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Gagal mengambil daftar peminjaman: \${e.toString()}');
    }
  }

  Future<void> gantiStatusAdministratif(String id, String status) async {
    try {
      await _supabaseClient
          .from(tableName)
          .update({'status': status})
          .eq('id_peminjaman', id);
    } catch (e) {
      throw Exception('Gagal memperbarui status: \${e.toString()}');
    }
  }
}
