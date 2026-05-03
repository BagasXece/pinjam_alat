class Alat {
  final String id;
  final String namaAlat;
  final String kategoriId;
  final String subkategoriId;
  final String deskripsi;
  final bool statusAktif;  Alat({
    required this.id,
    required this.namaAlat,
    this.kategoriId = '',
    this.subkategoriId = '',
    this.deskripsi = '',
    this.statusAktif = true,
  });  factory Alat.fromJson(Map<String, dynamic> json) {
    return Alat(
      id: json['id'] as String? ?? json['id_alat'] as String? ?? '',
      namaAlat: json['nama_alat'] as String? ?? '',
      kategoriId:
          json['kategori_id'] as String? ?? json['kategori'] as String? ?? '',
      subkategoriId:
          json['subkategori_id'] as String? ??
          json['subkategori'] as String? ??
          '',
      deskripsi: json['deskripsi'] as String? ?? '',
      statusAktif: json['status_aktif'] as bool? ?? true,
    );
  }  Map<String, dynamic> toJson() {
    return {
      'nama_alat': namaAlat,
      'kategori_id': kategoriId,
      'subkategori_id': subkategoriId,
      'deskripsi': deskripsi,
      'status_aktif': statusAktif,
      // id tidak dikirim saat insert jika auto-generate
    };
  }
}
