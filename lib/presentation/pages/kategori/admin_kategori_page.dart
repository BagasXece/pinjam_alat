import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/kategori/kategori_bloc.dart';
import '../../blocs/kategori/kategori_event.dart';
import '../../blocs/kategori/kategori_state.dart';

class AdminKategoriPage extends StatefulWidget {
  const AdminKategoriPage({super.key});
  @override
  State<AdminKategoriPage> createState() => _AdminKategoriPageState();
}

class _AdminKategoriPageState extends State<AdminKategoriPage> {
  @override
  void initState() {
    super.initState();
    context.read<KategoriBloc>().add(LoadKategori());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Manajemen Kategori"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () =>
                context.read<KategoriBloc>().add(RefreshKategori()),
          ),
        ],
      ),
      body: BlocBuilder<KategoriBloc, KategoriState>(
        builder: (context, state) {
          if (state is KategoriLoading || state is KategoriInitial) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is KategoriError) {
            return Center(child: Text("Error: \${state.message}"));
          } else if (state is KategoriLoaded) {
            if (state.kategoriList.isEmpty) {
              return const Center(child: Text("Belum ada Kategori."));
            }
            return ListView.builder(
              itemCount: state.kategoriList.length,
              itemBuilder: (context, index) {
                final kat = state.kategoriList[index];
                return ExpansionTile(
                  title: Text(
                    kat.nama,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  trailing: Wrap(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.add, size: 20),
                        onPressed: () => _showSubKategoriForm(context, kat.id),
                        tooltip: "Tambah SubKategori",
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete,
                          size: 20,
                          color: Colors.red,
                        ),
                        onPressed: () => _confirmDelete(context, kat.id),
                      ),
                    ],
                  ),
                  children: kat.subKategoriList.map((sub) {
                    return ListTile(
                      contentPadding: const EdgeInsets.only(
                        left: 40,
                        right: 16,
                      ),
                      title: Text(sub.nama),
                      trailing: IconButton(
                        icon: const Icon(Icons.edit, size: 16),
                        onPressed: () {
                          // TODO: Form Update SubKategori
                        },
                      ),
                    );
                  }).toList(),
                );
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showKategoriForm(context),
        tooltip: "Tambah Kategori Inti",
        child: const Icon(Icons.add_to_photos),
      ),
    );
  }

  void _showKategoriForm(BuildContext context) {
    String nama = '';
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Tambah Kategori Baru"),
        content: TextField(
          decoration: const InputDecoration(labelText: "Nama Kategori"),
          onChanged: (val) => nama = val,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            onPressed: () {
              if (nama.isNotEmpty) {
                context.read<KategoriBloc>().add(CreateKategori(nama));
                Navigator.pop(ctx);
              }
            },
            child: const Text("Simpan"),
          ),
        ],
      ),
    );
  }

  void _showSubKategoriForm(BuildContext context, String kategoriId) {
    String nama = '';
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Tambah Sub-Kategori"),
        content: TextField(
          decoration: const InputDecoration(labelText: "Nama Sub-Kategori"),
          onChanged: (val) => nama = val,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            onPressed: () {
              if (nama.isNotEmpty) {
                context.read<KategoriBloc>().add(
                  CreateSubKategori(kategoriId: kategoriId, nama: nama),
                );
                Navigator.pop(ctx);
              }
            },
            child: const Text("Simpan"),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Hapus Kategori"),
        content: const Text(
          "Apakah Anda yakin menghapus kategori ini? Aksi ini akan dibatalkan otomatis oleh database bila kategori masih digunakan alat.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () {
              context.read<KategoriBloc>().add(DeleteKategori(id));
              Navigator.pop(ctx);
            },
            child: const Text("Hapus"),
          ),
        ],
      ),
    );
  }
}
