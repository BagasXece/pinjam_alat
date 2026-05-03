import 'package:equatable/equatable.dart';abstract class KategoriEvent extends Equatable {
  const KategoriEvent();  @override
  List<Object?> get props => [];
}class LoadKategori extends KategoriEvent {}class RefreshKategori extends KategoriEvent {}class CreateKategori extends KategoriEvent {
  final String nama;
  const CreateKategori(this.nama);
  @override
  List<Object?> get props => [nama];
}class CreateSubKategori extends KategoriEvent {
  final String kategoriId;
  final String nama;
  const CreateSubKategori({required this.kategoriId, required this.nama});
  @override
  List<Object?> get props => [kategoriId, nama];
}class UpdateKategori extends KategoriEvent {
  final String id;
  final String nama;
  const UpdateKategori({required this.id, required this.nama});
  @override
  List<Object?> get props => [id, nama];
}class UpdateSubKategori extends KategoriEvent {
  final String id;
  final String nama;
  const UpdateSubKategori({required this.id, required this.nama});
  @override
  List<Object?> get props => [id, nama];
}class DeleteKategori extends KategoriEvent {
  final String id;
  const DeleteKategori(this.id);
  @override
  List<Object?> get props => [id];
}
