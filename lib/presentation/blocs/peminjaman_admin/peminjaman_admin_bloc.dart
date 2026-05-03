import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../domain/repositories/peminjaman_admin_repository.dart';
import '../../../../domain/services/audit_service.dart';
import 'peminjaman_admin_event.dart';
import 'peminjaman_admin_state.dart';class PeminjamanAdminBloc
    extends Bloc<PeminjamanAdminEvent, PeminjamanAdminState> {
  final PeminjamanAdminRepository _repository;
  final AuditService _auditService = AuditService();  PeminjamanAdminBloc({required PeminjamanAdminRepository repository})
    : _repository = repository,
      super(PeminjamanAdminInitial()) {
    on<LoadPeminjaman>(_onLoadPeminjaman);
    on<RefreshPeminjaman>(_onRefreshPeminjaman);
    on<UpdatePeminjamanAdmin>(_onUpdatePeminjamanAdmin);
  }  Future<void> _onLoadPeminjaman(
    LoadPeminjaman event,
    Emitter<PeminjamanAdminState> emit,
  ) async {
    emit(PeminjamanAdminLoading());
    try {
      final data = await _repository.getSemuaPeminjaman();
      emit(PeminjamanAdminLoaded(peminjamanList: data));
    } catch (e) {
      emit(PeminjamanAdminError(message: e.toString()));
    }
  }  Future<void> _onRefreshPeminjaman(
    RefreshPeminjaman event,
    Emitter<PeminjamanAdminState> emit,
  ) async {
    try {
      final data = await _repository.getSemuaPeminjaman();
      emit(PeminjamanAdminLoaded(peminjamanList: data));
    } catch (e) {
      emit(
        PeminjamanAdminError(
          message: "Gagal menyegarkan data peminjaman: \${e.toString()}",
        ),
      );
    }
  }  Future<void> _onUpdatePeminjamanAdmin(
    UpdatePeminjamanAdmin event,
    Emitter<PeminjamanAdminState> emit,
  ) async {
    try {
      await _repository.gantiStatusAdministratif(event.id, event.newStatus);
      _auditService.logAction(
        actionType: 'ADMIN_UPDATE',
        entityType: 'peminjaman',
        entityId: event.id,
        metadata: {'new_status': event.newStatus},
      );
      add(RefreshPeminjaman());
    } catch (e) {
      emit(PeminjamanAdminError(message: e.toString()));
      add(RefreshPeminjaman());
    }
  }
}
