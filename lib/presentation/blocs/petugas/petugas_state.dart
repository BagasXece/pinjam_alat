import 'package:equatable/equatable.dart';
import '../../../../domain/models/peminjaman.dart';abstract class PetugasState extends Equatable {
  const PetugasState();  @override
  List<Object?> get props => [];
}class PetugasInitial extends PetugasState {}class PetugasLoading extends PetugasState {}class PetugasLoaded extends PetugasState {
  final List<Peminjaman> pendingPeminjaman;
  final List<Peminjaman> riwayatPeminjaman;  const PetugasLoaded({
    required this.pendingPeminjaman,
    required this.riwayatPeminjaman,
  });  @override
  List<Object?> get props => [pendingPeminjaman, riwayatPeminjaman];
}class PetugasError extends PetugasState {
  final String message;
  const PetugasError({required this.message});
  @override
  List<Object?> get props => [message];
}
