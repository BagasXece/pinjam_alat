class Peminjaman {
  final String id;
  final String alatId;
  final String userId;
  final String namaAlat; // Joined
  final String emailPeminjam; // Joined
  final String status;
  final DateTime? tanggalPinjam;
  final DateTime? tanggalKembali;  Peminjaman({
    required this.id,
    required this.alatId,
    required this.userId,
    required this.status,
    this.namaAlat = '',
    this.emailPeminjam = '',
    this.tanggalPinjam,
    this.tanggalKembali,
  });  factory Peminjaman.fromJson(Map<String, dynamic> json) {
    // Handling foreign key joins format depending on Supabase query
    var alatData = json['alat'] as Map<String, dynamic>?;
    var profileData = json['profiles'] as Map<String, dynamic>?;    return Peminjaman(
      id: json['id'] as String? ?? '',
      alatId: json['alat_id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      status: json['status'] as String? ?? 'pending',
      namaAlat: alatData?['nama_alat'] as String? ?? '',
      emailPeminjam: profileData?['email'] as String? ?? '',
      tanggalPinjam: json['tanggal_pinjam'] != null
          ? DateTime.parse(json['tanggal_pinjam'])
          : null,
      tanggalKembali: json['tanggal_kembali'] != null
          ? DateTime.parse(json['tanggal_kembali'])
          : null,
    );
  }
}
