class Kategori {
  final String id;
  final String nama;
  final List<SubKategori> subKategoriList;  Kategori({
    required this.id,
    required this.nama,
    this.subKategoriList = const [],
  });  factory Kategori.fromJson(Map<String, dynamic> json) {
    var subKategoriJson = json['subkategori'] as List?;
    List<SubKategori> subKategoriList = subKategoriJson != null
        ? subKategoriJson.map((i) => SubKategori.fromJson(i)).toList()
        : [];    return Kategori(
      id: json['id'] as String? ?? '',
      nama: json['nama'] as String? ?? '',
      subKategoriList: subKategoriList,
    );
  }
}class SubKategori {
  final String id;
  final String kategoriId;
  final String nama;  SubKategori({required this.id, required this.kategoriId, required this.nama});  factory SubKategori.fromJson(Map<String, dynamic> json) {
    return SubKategori(
      id: json['id'] as String? ?? '',
      kategoriId: json['kategori_id'] as String? ?? '',
      nama: json['nama'] as String? ?? '',
    );
  }
}
