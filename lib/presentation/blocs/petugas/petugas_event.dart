import 'package:equatable/equatable.dart';abstract class PetugasEvent extends Equatable {
  const PetugasEvent();  @override
  List<Object?> get props => [];
}class LoadDashboardPetugas extends PetugasEvent {}class ApprovePeminjaman extends PetugasEvent {
  final String peminjamanId;
  const ApprovePeminjaman(this.peminjamanId);  @override
  List<Object?> get props => [peminjamanId];
}class RejectPeminjaman extends PetugasEvent {
  final String peminjamanId;
  const RejectPeminjaman(this.peminjamanId);  @override
  List<Object?> get props => [peminjamanId];
}class ProcessPengembalian extends PetugasEvent {
  final String peminjamanId;
  const ProcessPengembalian(this.peminjamanId);  @override
  List<Object?> get props => [peminjamanId];
}
