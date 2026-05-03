import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/kategori.dart';class KategoriRepository {
  final SupabaseClient _supabaseClient;
  static const String tableNameKat = 'kategori';
  static const String tableNameSubKat = 'subkategori';  KategoriRepository({SupabaseClient? supabaseClient})
    : _supabaseClient = supabaseClient ?? Supabase.instance.client;  Future<List<Kategori>> getKategoriWithSub() async {
    try {
      // Asumsi Join tabel kategori -> subkategori
      // Jika error, periksa API Query Supabase
      final response = await _supabaseClient
          .from(tableNameKat)
          .select('id, nama, subkategori(id, kategori_id, nama)');
      return (response as List<dynamic>)
          .map((data) => Kategori.fromJson(data as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Gagal mengambil daftar kategori: \${e.toString()}');
    }
  }  Future<void> createKategori(String nama) async {
    try {
      await _supabaseClient.from(tableNameKat).insert({'nama': nama});
    } catch (e) {
      throw Exception('Gagal menambah kategori: \${e.toString()}');
    }
  }  Future<void> createSubKategori(String kategoriId, String nama) async {
    try {
      await _supabaseClient.from(tableNameSubKat).insert({
        'kategori_id': kategoriId,
        'nama': nama,
      });
    } catch (e) {
      throw Exception('Gagal menambah subkategori: \${e.toString()}');
    }
  }  Future<void> updateKategori(String id, String nama) async {
    try {
      await _supabaseClient
          .from(tableNameKat)
          .update({'nama': nama})
          .eq('id', id);
    } catch (e) {
      throw Exception('Gagal mengupdate kategori: \${e.toString()}');
    }
  }  Future<void> updateSubKategori(String id, String nama) async {
    try {
      await _supabaseClient
          .from(tableNameSubKat)
          .update({'nama': nama})
          .eq('id', id);
    } catch (e) {
      throw Exception('Gagal mengupdate subkategori: \${e.toString()}');
    }
  }  Future<void> deleteKategori(String id) async {
    try {
      // Perlu dicek apakah masih ada alat yg menggunakan kategori ini.
      // Divalidasi oleh constraint DB Supabase. catch akan menagkap jika constraint fail.
      await _supabaseClient.from(tableNameKat).delete().eq('id', id);
    } catch (e) {
      throw Exception(
        'Gagal menghapus kategori. Pastikan tidak ada subkategori / alat yang menggunakannya. (\${e.toString()})',
      );
    }
  }
}
