class Alat {
  final String id;
  final String kode;
  final String namaAlat;
  final String kategoriId; // Might be empty depending on join
  final String subkategoriId;
  final String kondisi;
  final String status;
  final int hargaPerkiraan;
  final String? lokasi;
  final String? fotoUrl;
  final bool statusAktif;

  Alat({
    required this.id,
    this.kode = '',
    required this.namaAlat,
    this.kategoriId = '',
    this.subkategoriId = '',
    this.kondisi = 'baik',
    this.status = 'tersedia',
    this.hargaPerkiraan = 0,
    this.lokasi,
    this.fotoUrl,
    this.statusAktif = true,
  });

  factory Alat.fromJson(Map<String, dynamic> json) {
    // Menghandle join untuk kategori ID dari sub_kategori_alat jika disematkan
    final subKat = json['sub_kategori_alat'] as Map<String, dynamic>?;
    final katId =
        subKat?['kategori_id'] as String? ??
        json['kategori_id'] as String? ??
        '';

    return Alat(
      id: json['id_alat'] as String? ?? json['id'] as String? ?? '',
      kode: json['kode'] as String? ?? '',
      namaAlat: json['nama'] as String? ?? json['nama_alat'] as String? ?? '',
      kategoriId: katId,
      subkategoriId: json['sub_kategori_id'] as String? ?? '',
      kondisi: json['kondisi'] as String? ?? 'baik',
      status: json['status'] as String? ?? 'tersedia',
      hargaPerkiraan: json['harga_perkiraan'] as int? ?? 0,
      lokasi: json['lokasi'] as String?,
      fotoUrl: json['foto_url'] as String?,
      statusAktif:
          json['deleted_at'] == null &&
          (json['status'] as String? ?? 'tersedia') != 'tidak_tersedia',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'kode': kode,
      'nama': namaAlat,
      'sub_kategori_id': subkategoriId,
      'kondisi': kondisi,
      'status': status,
      'harga_perkiraan': hargaPerkiraan,
      'lokasi': lokasi,
      'foto_url': fotoUrl,
    };
  }
}
