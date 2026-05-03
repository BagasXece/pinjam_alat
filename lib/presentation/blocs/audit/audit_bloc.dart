import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../domain/services/audit_service.dart';
import 'audit_event.dart';
import 'audit_state.dart';class AuditBloc extends Bloc<AuditEvent, AuditState> {
  final AuditService _auditService;  AuditBloc({AuditService? auditService})
    : _auditService = auditService ?? AuditService(),
      super(AuditInitial()) {
    on<LoadLogs>(_onLoadLogs);
    on<RefreshLogs>(_onRefreshLogs);
  }  Future<void> _onLoadLogs(LoadLogs event, Emitter<AuditState> emit) async {
    emit(AuditLoading());
    try {
      final rawData = await _auditService.getLogs(limit: 100);
      emit(AuditLoaded(logs: rawData));
    } catch (e) {
      emit(AuditError(message: e.toString()));
    }
  }  Future<void> _onRefreshLogs(
    RefreshLogs event,
    Emitter<AuditState> emit,
  ) async {
    try {
      final rawData = await _auditService.getLogs(limit: 100);
      emit(AuditLoaded(logs: rawData));
    } catch (e) {
      emit(AuditError(message: e.toString()));
    }
  }
}
