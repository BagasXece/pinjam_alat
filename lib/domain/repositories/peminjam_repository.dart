import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/peminjaman.dart';
import '../models/alat.dart';class PeminjamRepository {
  final SupabaseClient _supabaseClient;
  static const String tablePeminjaman = 'peminjaman';
  static const String tableAlat = 'alat';  PeminjamRepository({SupabaseClient? supabaseClient})
    : _supabaseClient = supabaseClient ?? Supabase.instance.client;  Future<List<Alat>> getAvailableAlat() async {
    try {
      final response = await _supabaseClient
          .from(tableAlat)
          .select()
          .eq('status_aktif', true);
      return (response as List<dynamic>)
          .map((data) => Alat.fromJson(data as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Gagal mengambil daftar alat: \${e.toString()}');
    }
  }  Future<List<Peminjaman>> getMyPeminjaman(String userId) async {
    try {
      final response = await _supabaseClient
          .from(tablePeminjaman)
          .select('*, alat(nama_alat), profiles(email)')
          .eq('user_id', userId)
          .order('tanggal_pinjam', ascending: false);
      return (response as List<dynamic>)
          .map((data) => Peminjaman.fromJson(data as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception(
        'Gagal mengambil daftar peminjaman Anda: \${e.toString()}',
      );
    }
  }  Future<void> createPeminjaman(String userId, String alatId) async {
    try {
      await _supabaseClient.from(tablePeminjaman).insert({
        'user_id': userId,
        'alat_id': alatId,
        'status': 'diajukan',
        'tanggal_pinjam': DateTime.now()
            .toIso8601String(), // Optional, depends on how you handle dates
      });
    } catch (e) {
      throw Exception('Gagal mengajukan peminjaman: ${e.toString()}');
    }
  }  Future<void> returnAlat(String peminjamanId) async {
    try {
      final response = await _supabaseClient.functions.invoke(
        'peminjaman-process-return',
        body: {'peminjaman_id': peminjamanId, 'trigger': 'RETURN_PEMINJAM'},
      );
      if (response.status != 200) {
        throw Exception(
          response.data['error'] ?? 'Gagal memproses pengembalian',
        );
      }
    } catch (e) {
      throw Exception('Gagal memproses pengembalian: ${e.toString()}');
    }
  }
}
