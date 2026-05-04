import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/kategori.dart';

class KategoriRepository {
  final SupabaseClient _supabaseClient;
  static const String tableNameKat = 'kategori_alat';
  static const String tableNameSubKat = 'sub_kategori_alat';

  KategoriRepository({SupabaseClient? supabaseClient})
    : _supabaseClient = supabaseClient ?? Supabase.instance.client;

  Future<List<Kategori>> getKategoriWithSub() async {
    try {
      // Join tabel kategori_alat -> sub_kategori_alat
      final response = await _supabaseClient
          .from(tableNameKat)
          .select(
            'id_kategori, kode, nama, sub_kategori_alat(id_sub_kategori, kategori_id, kode, nama)',
          )
          .isFilter('deleted_at', null); // Don't show deleted categories
      return (response as List<dynamic>)
          .map((data) => Kategori.fromJson(data as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Gagal mengambil daftar kategori: \${e.toString()}');
    }
  }

  Future<void> createKategori(String nama) async {
    try {
      await _supabaseClient.from(tableNameKat).insert({
        'nama': nama,
        'kode': 'K-\${DateTime.now().millisecondsSinceEpoch}',
      });
    } catch (e) {
      throw Exception('Gagal menambah kategori: \${e.toString()}');
    }
  }

  Future<void> createSubKategori(String kategoriId, String nama) async {
    try {
      await _supabaseClient.from(tableNameSubKat).insert({
        'kategori_id': kategoriId,
        'nama': nama,
        'kode': 'S-\${DateTime.now().millisecondsSinceEpoch}',
      });
    } catch (e) {
      throw Exception('Gagal menambah subkategori: \${e.toString()}');
    }
  }

  Future<void> updateKategori(String id, String nama) async {
    try {
      await _supabaseClient
          .from(tableNameKat)
          .update({'nama': nama})
          .eq('id_kategori', id);
    } catch (e) {
      throw Exception('Gagal mengupdate kategori: \${e.toString()}');
    }
  }

  Future<void> updateSubKategori(String id, String nama) async {
    try {
      await _supabaseClient
          .from(tableNameSubKat)
          .update({'nama': nama})
          .eq('id_sub_kategori', id);
    } catch (e) {
      throw Exception('Gagal mengupdate subkategori: \${e.toString()}');
    }
  }

  Future<void> deleteKategori(String id) async {
    try {
      // Soft delete untuk kategori
      await _supabaseClient
          .from(tableNameKat)
          .update({'deleted_at': DateTime.now().toIso8601String()})
          .eq('id_kategori', id);
    } catch (e) {
      throw Exception('Gagal menghapus kategori. (\${e.toString()})');
    }
  }
}
