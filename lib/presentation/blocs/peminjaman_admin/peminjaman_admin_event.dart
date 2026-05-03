import 'package:equatable/equatable.dart';abstract class PeminjamanAdminEvent extends Equatable {
  const PeminjamanAdminEvent();  @override
  List<Object?> get props => [];
}class LoadPeminjaman extends PeminjamanAdminEvent {}class RefreshPeminjaman extends PeminjamanAdminEvent {}class UpdatePeminjamanAdmin extends PeminjamanAdminEvent {
  final String id;
  final String newStatus;
  const UpdatePeminjamanAdmin({required this.id, required this.newStatus});
  @override
  List<Object?> get props => [id, newStatus];
}
