import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/peminjaman.dart';

class PetugasRepository {
  final SupabaseClient _supabaseClient;

  PetugasRepository({SupabaseClient? supabaseClient})
    : _supabaseClient = supabaseClient ?? Supabase.instance.client;

  Future<List<Peminjaman>> getPendingPeminjaman() async {
    try {
      final response = await _supabaseClient
          .from('v_peminjaman_aktif_detail')
          .select()
          .inFilter('status_peminjaman', [
            'diajukan',
            'disetujui',
            'dipinjam',
          ]) // Actionable status oleh petugas
          .order('tanggal_pengajuan', ascending: false);
      return (response as List<dynamic>)
          .map((data) => Peminjaman.fromJson(data as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Gagal mengambil daftar peminjaman: ${e.toString()}');
    }
  }

  Future<List<Peminjaman>> getRiwayatPeminjaman() async {
    try {
      // Let's rewrite it to use direct query for safety so we get ALL history
      final historyResponse = await _supabaseClient
          .from('peminjaman')
          .select('*, app_users(email), peminjaman_item(alat_id, alat(nama))')
          .inFilter('status', ['dikembalikan', 'ditolak'])
          .order('updated_at', ascending: false);

      return (historyResponse as List<dynamic>)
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
      throw Exception('Gagal merubah status: \${e.toString()}');
    }
  }
}
