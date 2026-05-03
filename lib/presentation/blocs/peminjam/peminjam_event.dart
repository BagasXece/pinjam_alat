import 'package:equatable/equatable.dart';abstract class PeminjamEvent extends Equatable {
  const PeminjamEvent();  @override
  List<Object?> get props => [];
}class LoadDashboardPeminjam extends PeminjamEvent {
  final String userId;
  const LoadDashboardPeminjam(this.userId);  @override
  List<Object?> get props => [userId];
}class CreatePeminjaman extends PeminjamEvent {
  final String userId;
  final String alatId;
  const CreatePeminjaman({required this.userId, required this.alatId});  @override
  List<Object?> get props => [userId, alatId];
}class ReturnAlat extends PeminjamEvent {
  final String userId; // required to refresh dashboard
  final String peminjamanId;
  const ReturnAlat({required this.userId, required this.peminjamanId});  @override
  List<Object?> get props => [userId, peminjamanId];
}
