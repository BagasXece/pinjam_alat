import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/alat.dart';

class AlatRepository {
  final SupabaseClient _supabaseClient;
  static const String tableName = 'alat';

  AlatRepository({SupabaseClient? supabaseClient})
    : _supabaseClient = supabaseClient ?? Supabase.instance.client;

  Future<List<Alat>> getAlatList() async {
    try {
      // Don't show soft-deleted items unless admin? Better handle filter:
      final response = await _supabaseClient
          .from(tableName)
          .select()
          .isFilter('deleted_at', null);
      return (response as List<dynamic>)
          .map((data) => Alat.fromJson(data as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Gagal mengambil daftar alat: \${e.toString()}');
    }
  }

  Future<void> createAlat(Alat alat) async {
    try {
      await _supabaseClient.from(tableName).insert(alat.toJson());
    } catch (e) {
      throw Exception('Gagal menambah alat: \${e.toString()}');
    }
  }

  Future<void> updateAlat(String id, Alat alat) async {
    try {
      await _supabaseClient
          .from(tableName)
          .update(alat.toJson())
          .eq('id_alat', id);
    } catch (e) {
      throw Exception('Gagal mengupdate alat: \${e.toString()}');
    }
  }

  Future<void> deleteAlat(String id) async {
    try {
      // Menggunakan soft-delete dengan update field deleted_at
      await _supabaseClient
          .from(tableName)
          .update({
            'deleted_at': DateTime.now().toIso8601String(),
            'status': 'tidak_tersedia',
          })
          .eq('id_alat', id);
    } catch (e) {
      throw Exception('Gagal menghapus alat: \${e.toString()}');
    }
  }
}
