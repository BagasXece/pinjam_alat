import 'package:equatable/equatable.dart';
import '../../../../domain/models/alat.dart';
import '../../../../domain/models/peminjaman.dart';abstract class PeminjamState extends Equatable {
  const PeminjamState();  @override
  List<Object?> get props => [];
}class PeminjamInitial extends PeminjamState {}class PeminjamLoading extends PeminjamState {}class PeminjamLoaded extends PeminjamState {
  final List<Alat> availableAlat;
  final List<Peminjaman> myPeminjaman;  const PeminjamLoaded({
    required this.availableAlat,
    required this.myPeminjaman,
  });  @override
  List<Object?> get props => [availableAlat, myPeminjaman];
}class PeminjamError extends PeminjamState {
  final String message;
  const PeminjamError({required this.message});
  @override
  List<Object?> get props => [message];
}
