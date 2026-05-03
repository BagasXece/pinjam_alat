import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/peminjaman_admin/peminjaman_admin_bloc.dart';
import '../../blocs/peminjaman_admin/peminjaman_admin_event.dart';
import '../../blocs/peminjaman_admin/peminjaman_admin_state.dart';class AdminPeminjamanPage extends StatefulWidget {
  const AdminPeminjamanPage({super.key});  @override
  State<AdminPeminjamanPage> createState() => _AdminPeminjamanPageState();
}class _AdminPeminjamanPageState extends State<AdminPeminjamanPage> {
  @override
  void initState() {
    super.initState();
    context.read<PeminjamanAdminBloc>().add(LoadPeminjaman());
  }  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Data Peminjaman (Global)"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () =>
                context.read<PeminjamanAdminBloc>().add(RefreshPeminjaman()),
          ),
        ],
      ),
      body: BlocBuilder<PeminjamanAdminBloc, PeminjamanAdminState>(
        builder: (context, state) {
          if (state is PeminjamanAdminLoading ||
              state is PeminjamanAdminInitial) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is PeminjamanAdminError) {
            return Center(child: Text("Error: \${state.message}"));
          } else if (state is PeminjamanAdminLoaded) {
            if (state.peminjamanList.isEmpty) {
              return const Center(child: Text("Data Peminjaman Kosong."));
            }
            return ListView.builder(
              itemCount: state.peminjamanList.length,
              itemBuilder: (context, index) {
                final trx = state.peminjamanList[index];
                return Card(
                  child: ListTile(
                    title: Text(
                      trx.namaAlat.isNotEmpty
                          ? trx.namaAlat
                          : 'ID: \${trx.alatId}',
                    ),
                    subtitle: Text(
                      "Peminjam: \${trx.emailPeminjam.isNotEmpty ? trx.emailPeminjam : trx.userId}\nStatus: \${trx.status.toUpperCase()}",
                    ),
                    isThreeLine: true,
                    trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                    onTap: () {
                      _showDetailDialog(context, trx);
                    },
                  ),
                );
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }  void _showDetailDialog(BuildContext context, dynamic trx) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Detail Transaksi (Admin)"),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Alat ID: \${trx.alatId}"),
            Text("Peminjam ID: \${trx.userId}"),
            Text("Tgl Pinjam: \${trx.tanggalPinjam?.toString() ?? '-'}"),
            Text("Tgl Kembali: \${trx.tanggalKembali?.toString() ?? '-'}"),
            const SizedBox(height: 16),
            const Text("Status Administratif (Ubah Darurat):"),
            DropdownButton<String>(
              value: trx.status,
              items: const [
                DropdownMenuItem(value: 'pending', child: Text('Pending')),
                DropdownMenuItem(value: 'disetujui', child: Text('Disetujui')),
                DropdownMenuItem(value: 'dipinjam', child: Text('Dipinjam')),
                DropdownMenuItem(value: 'selesai', child: Text('Selesai')),
                DropdownMenuItem(value: 'ditolak', child: Text('Ditolak')),
              ],
              onChanged: (newStatus) {
                if (newStatus != null && newStatus != trx.status) {
                  context.read<PeminjamanAdminBloc>().add(
                    UpdatePeminjamanAdmin(id: trx.id, newStatus: newStatus),
                  );
                  Navigator.pop(ctx);
                }
              },
            ),
            const SizedBox(height: 8),
            const Text(
              "Hanya ubah status ini sebagai admin jika terjadi kesalahan operasi sistem Petugas.",
              style: TextStyle(color: Colors.red, fontSize: 10),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Tutup"),
          ),
        ],
      ),
    );
  }
}
