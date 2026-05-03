import 'package:equatable/equatable.dart';
import '../../../../domain/models/peminjaman.dart';abstract class PeminjamanAdminState extends Equatable {
  const PeminjamanAdminState();  @override
  List<Object?> get props => [];
}class PeminjamanAdminInitial extends PeminjamanAdminState {}class PeminjamanAdminLoading extends PeminjamanAdminState {}class PeminjamanAdminLoaded extends PeminjamanAdminState {
  final List<Peminjaman> peminjamanList;  const PeminjamanAdminLoaded({required this.peminjamanList});  @override
  List<Object?> get props => [peminjamanList];
}class PeminjamanAdminError extends PeminjamanAdminState {
  final String message;
  const PeminjamanAdminError({required this.message});
  @override
  List<Object?> get props => [message];
}
