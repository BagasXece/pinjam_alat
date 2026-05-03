import 'package:equatable/equatable.dart';
import '../../../../domain/models/alat.dart';abstract class AlatState extends Equatable {
  const AlatState();  @override
  List<Object?> get props => [];
}class AlatInitial extends AlatState {}class AlatLoading extends AlatState {}class AlatLoaded extends AlatState {
  final List<Alat> alatList;  const AlatLoaded({required this.alatList});  @override
  List<Object?> get props => [alatList];
}class AlatError extends AlatState {
  final String message;
  const AlatError({required this.message});
  @override
  List<Object?> get props => [message];
}
