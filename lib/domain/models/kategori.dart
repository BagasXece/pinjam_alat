class Kategori {
  final String id;
  final String kode;
  final String nama;
  final List<SubKategori> subKategoriList;

  Kategori({
    required this.id,
    this.kode = '',
    required this.nama,
    this.subKategoriList = const [],
  });

  factory Kategori.fromJson(Map<String, dynamic> json) {
    var subKategoriJson =
        json['sub_kategori_alat'] as List? ?? json['subkategori'] as List?;
    List<SubKategori> subKategoriList = subKategoriJson != null
        ? subKategoriJson.map((i) => SubKategori.fromJson(i)).toList()
        : [];

    return Kategori(
      id: json['id_kategori'] as String? ?? json['id'] as String? ?? '',
      kode: json['kode'] as String? ?? '',
      nama: json['nama'] as String? ?? '',
      subKategoriList: subKategoriList,
    );
  }
}

class SubKategori {
  final String id;
  final String kategoriId;
  final String kode;
  final String nama;

  SubKategori({
    required this.id,
    required this.kategoriId,
    this.kode = '',
    required this.nama,
  });

  factory SubKategori.fromJson(Map<String, dynamic> json) {
    return SubKategori(
      id: json['id_sub_kategori'] as String? ?? json['id'] as String? ?? '',
      kategoriId: json['kategori_id'] as String? ?? '',
      kode: json['kode'] as String? ?? '',
      nama: json['nama'] as String? ?? '',
    );
  }
}
