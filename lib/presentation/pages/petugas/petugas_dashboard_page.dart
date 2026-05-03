import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/auth/auth_event.dart';
import '../../blocs/petugas/petugas_bloc.dart';
import '../../blocs/petugas/petugas_event.dart';
import '../../blocs/petugas/petugas_state.dart';class PetugasDashboardPage extends StatefulWidget {
  const PetugasDashboardPage({super.key});  @override
  State<PetugasDashboardPage> createState() => _PetugasDashboardPageState();
}class _PetugasDashboardPageState extends State<PetugasDashboardPage> {
  @override
  void initState() {
    super.initState();
    context.read<PetugasBloc>().add(LoadDashboardPetugas());
  }  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Dashboard Petugas"),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () {
                context.read<PetugasBloc>().add(LoadDashboardPetugas());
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
              Tab(
                text: "Antrian Permohonan",
                icon: Icon(Icons.pending_actions),
              ),
              Tab(text: "Riwayat", icon: Icon(Icons.history_toggle_off)),
            ],
          ),
        ),
        body: BlocBuilder<PetugasBloc, PetugasState>(
          builder: (context, state) {
            if (state is PetugasLoading || state is PetugasInitial) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is PetugasError) {
              return Center(child: Text("Error: \${state.message}"));
            } else if (state is PetugasLoaded) {
              return TabBarView(
                children: [
                  _buildAntrianTab(context, state),
                  _buildRiwayatTab(context, state),
                ],
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }  Widget _buildAntrianTab(BuildContext context, PetugasLoaded state) {
    if (state.pendingPeminjaman.isEmpty) {
      return const Center(child: Text("Belum ada permohonan antrian."));
    }
    return ListView.builder(
      itemCount: state.pendingPeminjaman.length,
      itemBuilder: (context, index) {
        final trans = state.pendingPeminjaman[index];
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        trans.namaAlat.isNotEmpty
                            ? trans.namaAlat
                            : 'ID: \${trans.alatId}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    _buildStatusChip(trans.status),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  "Peminjam: \${trans.emailPeminjam.isNotEmpty ? trans.emailPeminjam : trans.userId}",
                ),
                Text(
                  "Waktu: \${trans.tanggalPinjam?.toLocal().toString().split('.')[0] ?? '-'}",
                ),
                const Divider(),
                _buildActionButtons(context, trans),
              ],
            ),
          ),
        );
      },
    );
  }  Widget _buildActionButtons(BuildContext context, dynamic trans) {
    if (trans.status == 'diajukan') {
      return Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton(
            onPressed: () {
              context.read<PetugasBloc>().add(RejectPeminjaman(trans.id));
            },
            child: const Text("Tolak", style: TextStyle(color: Colors.red)),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: () {
              context.read<PetugasBloc>().add(ApprovePeminjaman(trans.id));
            },
            child: const Text("Setujui"),
          ),
        ],
      );
    } else if (trans.status == 'disetujui') {
      return Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
            ),
            onPressed: () {
              // Serah terima fisik. Merubah disetujui jadi 'dipinjam'
              context.read<PetugasBloc>().add(ProcessPengembalian(trans.id));
            },
            child: const Text("Tandai Alat Diambil (DIPINJAM)"),
          ),
        ],
      );
    } else if (trans.status == 'dipinjam') {
      return const Padding(
        padding: EdgeInsets.only(top: 8.0),
        child: Text(
          "Menunggu peminjam mengembalikan...",
          style: TextStyle(color: Colors.orange, fontStyle: FontStyle.italic),
        ),
      );
    }
    return const SizedBox.shrink();
  }  Widget _buildRiwayatTab(BuildContext context, PetugasLoaded state) {
    if (state.riwayatPeminjaman.isEmpty) {
      return const Center(child: Text("Belum ada catatan riwayat."));
    }
    return ListView.builder(
      itemCount: state.riwayatPeminjaman.length,
      itemBuilder: (context, index) {
        final trans = state.riwayatPeminjaman[index];
        return ListTile(
          title: Text(trans.namaAlat),
          subtitle: Text(
            "Diselesaikan pada: \${trans.tanggalKembali?.toLocal().toString().split('.')[0] ?? '-'}",
          ),
          trailing: _buildStatusChip(trans.status),
        );
      },
    );
  }  Widget _buildStatusChip(String status) {
    Color bg = Colors.grey;
    if (status == 'diajukan') bg = Colors.orange;
    if (status == 'disetujui') bg = Colors.blue;
    if (status == 'dipinjam') bg = Colors.purple;
    if (status == 'dikembalikan') bg = Colors.green;
    if (status == 'ditolak') bg = Colors.red;    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg.withAlpha(50),
        border: Border.all(color: bg),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(color: bg, fontWeight: FontWeight.bold, fontSize: 10),
      ),
    );
  }
}
