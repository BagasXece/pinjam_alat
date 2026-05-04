import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/peminjaman.dart';
import '../models/alat.dart';

class PeminjamRepository {
  final SupabaseClient _supabaseClient;
  static const String tablePeminjaman = 'peminjaman';
  static const String tableAlat = 'alat';

  PeminjamRepository({SupabaseClient? supabaseClient})
    : _supabaseClient = supabaseClient ?? Supabase.instance.client;

  Future<List<Alat>> getAvailableAlat() async {
    try {
      final response = await _supabaseClient
          .from(tableAlat)
          .select()
          .eq('status', 'tersedia')
          .eq('kondisi', 'baik')
          .isFilter('deleted_at', null);
      return (response as List<dynamic>)
          .map((data) => Alat.fromJson(data as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Gagal mengambil daftar alat: \${e.toString()}');
    }
  }

  Future<List<Peminjaman>> getMyPeminjaman(String userId) async {
    try {
      final response = await _supabaseClient
          .from('v_peminjaman_aktif_detail')
          .select()
          .eq('peminjam_id', userId)
          .order('tanggal_pengajuan', ascending: false);
      return (response as List<dynamic>)
          .map((data) => Peminjaman.fromJson(data as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception(
        'Gagal mengambil daftar peminjaman Anda: \${e.toString()}',
      );
    }
  }

  Future<void> createPeminjaman(String userId, String alatId) async {
    try {
      // Calls stored procedure directly
      final response = await _supabaseClient.rpc(
        'sp_buat_peminjaman',
        params: {'p_peminjam_id': userId},
      );
      final String pmjId = response['p_peminjaman_id'] as String;

      await _supabaseClient.rpc(
        'sp_tambah_peminjaman_item',
        params: {
          'p_peminjaman_id': pmjId,
          'p_alat_id': alatId,
          'p_jatuh_tempo': null,
        },
      );
    } catch (e) {
      throw Exception('Gagal mengajukan peminjaman: \${e.toString()}');
    }
  }

  Future<void> returnAlat(String peminjamanId) async {
    // Usually peminjam doesn't return directly in the new schema (they must go through Petugas).
    // If we wanted to allow, we would invoke Edge function or RPC with their limits.
    throw Exception(
      'Peminjam tidak dapat melakukan pengembalian langsung, hubungi petugas.',
    );
  }
}
