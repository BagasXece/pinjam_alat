import 'package:equatable/equatable.dart';abstract class AuditState extends Equatable {
  const AuditState();  @override
  List<Object?> get props => [];
}class AuditInitial extends AuditState {}class AuditLoading extends AuditState {}class AuditLoaded extends AuditState {
  final List<dynamic> logs;  const AuditLoaded({required this.logs});  @override
  List<Object?> get props => [logs];
}class AuditError extends AuditState {
  final String message;
  const AuditError({required this.message});
  @override
  List<Object?> get props => [message];
}
