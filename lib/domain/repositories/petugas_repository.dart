import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/peminjaman.dart';

class PetugasRepository {
  final SupabaseClient _supabaseClient;
  static const String tablePeminjaman = 'peminjaman';
  PetugasRepository({SupabaseClient? supabaseClient})
    : _supabaseClient = supabaseClient ?? Supabase.instance.client;
  Future<List<Peminjaman>> getPendingPeminjaman() async {
    try {
      final response = await _supabaseClient
          .from(tablePeminjaman)
          .select('*, alat(nama_alat), profiles(email)')
          .inFilter('status', [
            'diajukan',
            'disetujui',
            'dipinjam',
          ]) // Actionable status oleh petugas
          .order('tanggal_pinjam', ascending: false);
      return (response as List<dynamic>)
          .map((data) => Peminjaman.fromJson(data as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Gagal mengambil daftar peminjaman: \${e.toString()}');
    }
  }

  Future<List<Peminjaman>> getRiwayatPeminjaman() async {
    try {
      final response = await _supabaseClient
          .from(tablePeminjaman)
          .select('*, alat(nama_alat), profiles(email)')
          .inFilter('status', ['dikembalikan', 'ditolak'])
          .order('tanggal_kembali', ascending: false);
      return (response as List<dynamic>)
          .map((data) => Peminjaman.fromJson(data as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Gagal mengambil riwayat peminjaman: \${e.toString()}');
    }
  }

  Future<void> updateStatus(
    String peminjamanId,
    String currentExpectedStatus,
    String nextStatus,
  ) async {
    try {
      if (currentExpectedStatus == 'diajukan' &&
          (nextStatus == 'disetujui' || nextStatus == 'ditolak')) {
        // Approve / Reject
        final String actionStr = nextStatus == 'disetujui'
            ? 'APPROVE'
            : 'REJECT';
        final response = await _supabaseClient.functions.invoke(
          'peminjaman-approve-reject',
          body: {'peminjaman_id': peminjamanId, 'action': actionStr},
        );
        if (response.status != 200) {
          throw Exception(response.data['error'] ?? 'Failed Approve/Reject');
        }
      } else if (currentExpectedStatus == 'disetujui' &&
          nextStatus == 'dipinjam') {
        // Handover
        final response = await _supabaseClient.functions.invoke(
          'peminjaman-process-return',
          body: {'peminjaman_id': peminjamanId, 'trigger': 'HANDOVER_PETUGAS'},
        );
        if (response.status != 200) {
          throw Exception(response.data['error'] ?? 'Failed Handover');
        }
      } else {
        throw Exception(
          "Gagal. Serverless mapping untuk status tidak ditemukan.",
        );
      }
    } catch (e) {
      throw Exception('Gagal merubah status: ${e.toString()}');
    }
  }
}
