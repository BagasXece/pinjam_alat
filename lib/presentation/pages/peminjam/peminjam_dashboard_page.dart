import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/auth/auth_event.dart';
import '../../blocs/peminjam/peminjam_bloc.dart';
import '../../blocs/peminjam/peminjam_event.dart';
import '../../blocs/peminjam/peminjam_state.dart';

class PeminjamDashboardPage extends StatefulWidget {
  const PeminjamDashboardPage({super.key});
  @override
  State<PeminjamDashboardPage> createState() => _PeminjamDashboardPageState();
}

class _PeminjamDashboardPageState extends State<PeminjamDashboardPage> {
  late final String currentUserId;
  @override
  void initState() {
    super.initState();
    // Diasumsikan AuthBloc telah menverifikasi dan me-login user
    final user = Supabase.instance.client.auth.currentUser;
    if (user != null) {
      currentUserId = user.id;
      context.read<PeminjamBloc>().add(LoadDashboardPeminjam(currentUserId));
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Dashboard Peminjam"),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () {
                context.read<PeminjamBloc>().add(
                  LoadDashboardPeminjam(currentUserId),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () {
                context.read<AuthBloc>().add(LogoutRequested());
              },
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: "Alat Tersedia", icon: Icon(Icons.handyman)),
              Tab(text: "Transaksi Saya", icon: Icon(Icons.history)),
            ],
          ),
        ),
        body: BlocBuilder<PeminjamBloc, PeminjamState>(
          builder: (context, state) {
            if (state is PeminjamLoading || state is PeminjamInitial) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is PeminjamError) {
              return Center(child: Text("Error: \${state.message}"));
            } else if (state is PeminjamLoaded) {
              return TabBarView(
                children: [
                  _buildTersediaTab(context, state),
                  _buildTransakiTab(context, state),
                ],
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildTersediaTab(BuildContext context, PeminjamLoaded state) {
    if (state.availableAlat.isEmpty) {
      return const Center(child: Text("Belum ada alat yang tersedia."));
    }
    return ListView.builder(
      itemCount: state.availableAlat.length,
      itemBuilder: (context, index) {
        final alat = state.availableAlat[index];
        return Card(
          child: ListTile(
            title: Text(
              alat.namaAlat,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text('Kondisi: \${alat.kondisi}'),
            trailing: ElevatedButton(
              onPressed: () {
                _confirmPinjam(context, alat.id, alat.namaAlat);
              },
              child: const Text("Pinjam Alat"),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTransakiTab(BuildContext context, PeminjamLoaded state) {
    if (state.myPeminjaman.isEmpty) {
      return const Center(
        child: Text("Anda belum memiliki riwayat peminjaman."),
      );
    }
    return ListView.builder(
      itemCount: state.myPeminjaman.length,
      itemBuilder: (context, index) {
        final trans = state.myPeminjaman[index];
        final isDipinjam = trans.status == 'dipinjam';
        return Card(
          child: ListTile(
            title: Text(
              trans.namaAlat.isNotEmpty
                  ? trans.namaAlat
                  : 'ID: \${trans.alatId}',
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Tgl Request: \${trans.tanggalPinjam?.toLocal().toString().split('.')[0] ?? '-'}",
                ),
                Text("Status: \${trans.status.toUpperCase()}"),
              ],
            ),
            isThreeLine: true,
            trailing: isDipinjam
                ? ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                    ),
                    onPressed: () {
                      _confirmKembali(context, trans.id, trans.namaAlat);
                    },
                    child: const Text("Kembalikan"),
                  )
                : const SizedBox.shrink(),
          ),
        );
      },
    );
  }

  void _confirmPinjam(BuildContext context, String alatId, String namaAlat) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Konfirmasi Peminjaman"),
        content: Text("Apakah Anda yakin ingin meminjam alat '$namaAlat'?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<PeminjamBloc>().add(
                CreatePeminjaman(userId: currentUserId, alatId: alatId),
              );
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Permohonan dikirim.")),
              );
            },
            child: const Text("Ya, Pinjam"),
          ),
        ],
      ),
    );
  }

  void _confirmKembali(BuildContext context, String pmjId, String namaAlat) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Selesaikan Peminjaman"),
        content: Text(
          "Apakah Anda yakin ingin mengembalikan '$namaAlat' ke petugas saat ini? Status akan otomatis pindah ke 'dikembalikan'.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            onPressed: () {
              context.read<PeminjamBloc>().add(
                ReturnAlat(userId: currentUserId, peminjamanId: pmjId),
              );
              Navigator.pop(ctx);
            },
            child: const Text("Konfirmasi"),
          ),
        ],
      ),
    );
  }
}
