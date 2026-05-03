import 'package:equatable/equatable.dart';abstract class AuditEvent extends Equatable {
  const AuditEvent();  @override
  List<Object?> get props => [];
}class LoadLogs extends AuditEvent {}class RefreshLogs extends AuditEvent {}
