class Peminjaman {
  final String id;
  final String kodePeminjaman;
  final String alatId; // Will map to first item in UI
  final String userId;
  final String namaAlat; // Joined
  final String emailPeminjam; // Joined
  final String status;
  final DateTime? tanggalPinjam;
  final DateTime? tanggalKembali;

  Peminjaman({
    required this.id,
    this.kodePeminjaman = '',
    required this.alatId,
    required this.userId,
    required this.status,
    this.namaAlat = '',
    this.emailPeminjam = '',
    this.tanggalPinjam,
    this.tanggalKembali,
  });

  factory Peminjaman.fromJson(Map<String, dynamic> json) {
    // Determine data source (could be from table join, or from view)
    String aId = json['alat_id'] as String? ?? '';
    String nAlat = json['nama_alat'] as String? ?? '';
    DateTime? tKembali;

    // Support relation format `peminjaman_item(..., alat(...))`
    var items = json['peminjaman_item'] as List<dynamic>?;
    if (items != null && items.isNotEmpty) {
      final firstItem = items[0] as Map<String, dynamic>;
      aId = firstItem['alat_id'] as String? ?? '';

      final alatData = firstItem['alat'] as Map<String, dynamic>?;
      if (alatData != null) {
        nAlat =
            alatData['nama'] as String? ??
            alatData['nama_alat'] as String? ??
            '';
      }

      // Attempt to check returns if returning
      final pengembalian = firstItem['pengembalian_item'] as List<dynamic>?;
      if (pengembalian != null && pengembalian.isNotEmpty) {
        final ret = pengembalian[0] as Map<String, dynamic>;
        tKembali = ret['dikembalikan_pada'] != null
            ? DateTime.parse(ret['dikembalikan_pada'])
            : null;
      }
    } else {
      // Fallback for custom views (e.g., v_keterlambatan_detail or v_peminjaman_aktif_detail)
      tKembali = json['tanggal_kembali'] != null
          ? DateTime.parse(json['tanggal_kembali'])
          : null;
    }

    var profileData =
        json['app_users'] as Map<String, dynamic>? ??
        json['profiles'] as Map<String, dynamic>?;

    return Peminjaman(
      id: json['id_peminjaman'] as String? ?? json['id'] as String? ?? '',
      kodePeminjaman: json['kode_peminjaman'] as String? ?? '',
      alatId: aId,
      userId:
          json['peminjam_id'] as String? ?? json['user_id'] as String? ?? '',
      status:
          json['status_peminjaman'] as String? ??
          json['status'] as String? ??
          'menunggu',
      namaAlat: nAlat,
      emailPeminjam:
          profileData?['email'] as String? ??
          json['email_peminjam'] as String? ??
          '',
      tanggalPinjam: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : (json['tanggal_pinjam'] != null
                ? DateTime.parse(json['tanggal_pinjam'])
                : null),
      tanggalKembali: tKembali,
    );
  }
}
