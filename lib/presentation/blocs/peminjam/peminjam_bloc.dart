import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../domain/repositories/peminjam_repository.dart';
import '../../../../domain/services/audit_service.dart';
import 'peminjam_event.dart';
import 'peminjam_state.dart';class PeminjamBloc extends Bloc<PeminjamEvent, PeminjamState> {
  final PeminjamRepository _repository;
  final AuditService _auditService = AuditService();  PeminjamBloc({required PeminjamRepository repository})
    : _repository = repository,
      super(PeminjamInitial()) {
    on<LoadDashboardPeminjam>(_onLoadDashboard);
    on<CreatePeminjaman>(_onCreatePeminjaman);
    on<ReturnAlat>(_onReturnAlat);
  }  Future<void> _onLoadDashboard(
    LoadDashboardPeminjam event,
    Emitter<PeminjamState> emit,
  ) async {
    emit(PeminjamLoading());
    try {
      final availableAlats = await _repository.getAvailableAlat();
      final myPeminjaman = await _repository.getMyPeminjaman(event.userId);
      emit(
        PeminjamLoaded(
          availableAlat: availableAlats,
          myPeminjaman: myPeminjaman,
        ),
      );
    } catch (e) {
      emit(PeminjamError(message: e.toString()));
    }
  }  Future<void> _onCreatePeminjaman(
    CreatePeminjaman event,
    Emitter<PeminjamState> emit,
  ) async {
    try {
      await _repository.createPeminjaman(event.userId, event.alatId);
      _auditService.logAction(
        actionType: 'CREATE',
        entityType: 'peminjaman',
        entityId: event.alatId,
      );
      add(LoadDashboardPeminjam(event.userId));
    } catch (e) {
      emit(PeminjamError(message: e.toString()));
    }
  }  Future<void> _onReturnAlat(
    ReturnAlat event,
    Emitter<PeminjamState> emit,
  ) async {
    try {
      await _repository.returnAlat(event.peminjamanId);
      _auditService.logAction(
        actionType: 'UPDATE',
        entityType: 'peminjaman',
        entityId: event.peminjamanId,
        metadata: {'status': 'dikembalikan'},
      );
      add(LoadDashboardPeminjam(event.userId));
    } catch (e) {
      emit(PeminjamError(message: e.toString()));
    }
  }
}
