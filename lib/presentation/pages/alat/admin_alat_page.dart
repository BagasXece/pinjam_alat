import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/alat/alat_bloc.dart';
import '../../blocs/alat/alat_event.dart';
import '../../blocs/alat/alat_state.dart';
import '../../../../domain/models/alat.dart';class AdminAlatPage extends StatefulWidget {
  const AdminAlatPage({super.key});
  @override
  State<AdminAlatPage> createState() => _AdminAlatPageState();
}class _AdminAlatPageState extends State<AdminAlatPage> {
  @override
  void initState() {
    super.initState();
    context.read<AlatBloc>().add(LoadAlat());
  }  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Manajemen Alat"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<AlatBloc>().add(RefreshAlat()),
          ),
        ],
      ),
      body: BlocBuilder<AlatBloc, AlatState>(
        builder: (context, state) {
          if (state is AlatLoading || state is AlatInitial) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is AlatError) {
            return Center(child: Text("Error: \${state.message}"));
          } else if (state is AlatLoaded) {
            if (state.alatList.isEmpty) {
              return const Center(child: Text("Belum ada alat."));
            }
            return ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: state.alatList.length,
              itemBuilder: (context, index) {
                final alat = state.alatList[index];
                return Card(
                  child: ListTile(
                    title: Text(
                      alat.namaAlat,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      alat.deskripsi.isNotEmpty
                          ? alat.deskripsi
                          : 'Tidak ada deskripsi',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Switch(
                      value: alat.statusAktif,
                      activeTrackColor: Theme.of(
                        context,
                      ).colorScheme.primary.withAlpha(128),
                      activeThumbColor: Theme.of(context).colorScheme.primary,
                      onChanged: (val) {
                        // Soft delete / Toggle active
                        final updatedAlat = Alat(
                          id: alat.id,
                          namaAlat: alat.namaAlat,
                          kategoriId: alat.kategoriId,
                          subkategoriId: alat.subkategoriId,
                          deskripsi: alat.deskripsi,
                          statusAktif: val, // <--- Update value
                        );
                        context.read<AlatBloc>().add(UpdateAlat(updatedAlat));
                      },
                    ),
                  ),
                );
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Implementasi form penambahan Alat
          _showAlatForm(context, null);
        },
        child: const Icon(Icons.add),
      ),
    );
  }  void _showAlatForm(BuildContext context, Alat? existingAlat) {
    String nama = existingAlat?.namaAlat ?? '';
    String deskripsi = existingAlat?.deskripsi ?? '';    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
            left: 16,
            right: 16,
            top: 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                existingAlat == null ? "Tambah Alat" : "Edit Alat",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: nama,
                decoration: const InputDecoration(labelText: "Nama Alat"),
                onChanged: (val) => nama = val,
              ),
              const SizedBox(height: 8),
              TextFormField(
                initialValue: deskripsi,
                decoration: const InputDecoration(labelText: "Deskripsi"),
                onChanged: (val) => deskripsi = val,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  if (nama.isNotEmpty) {
                    final newAlat = Alat(
                      id:
                          existingAlat?.id ??
                          '', // kosong akan diinsert db jadi uuid (DB setelan)
                      namaAlat: nama,
                      deskripsi: deskripsi,
                    );
                    if (existingAlat == null) {
                      context.read<AlatBloc>().add(CreateAlat(newAlat));
                    } else {
                      context.read<AlatBloc>().add(UpdateAlat(newAlat));
                    }
                    Navigator.pop(ctx);
                  }
                },
                child: const Text("Simpan"),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }
}
