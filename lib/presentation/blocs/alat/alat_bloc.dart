import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../domain/repositories/alat_repository.dart';
import '../../../../domain/services/audit_service.dart';
import 'alat_event.dart';
import 'alat_state.dart';class AlatBloc extends Bloc<AlatEvent, AlatState> {
  final AlatRepository _repository;
  final AuditService _auditService = AuditService();  AlatBloc({required AlatRepository repository})
    : _repository = repository,
      super(AlatInitial()) {
    on<LoadAlat>(_onLoadAlat);
    on<RefreshAlat>(_onRefreshAlat);
    on<CreateAlat>(_onCreateAlat);
    on<UpdateAlat>(_onUpdateAlat);
    on<DeleteAlat>(_onDeleteAlat);
  }  Future<void> _onLoadAlat(LoadAlat event, Emitter<AlatState> emit) async {
    emit(AlatLoading());
    try {
      final data = await _repository.getAlatList();
      emit(AlatLoaded(alatList: data));
    } catch (e) {
      emit(AlatError(message: e.toString()));
    }
  }  Future<void> _onRefreshAlat(
    RefreshAlat event,
    Emitter<AlatState> emit,
  ) async {
    try {
      final data = await _repository.getAlatList();
      emit(AlatLoaded(alatList: data));
    } catch (e) {
      emit(AlatError(message: "Gagal menyegarkan data: \${e.toString()}"));
    }
  }  Future<void> _onCreateAlat(CreateAlat event, Emitter<AlatState> emit) async {
    try {
      await _repository.createAlat(event.alat);
      _auditService.logAction(
        actionType: 'CREATE',
        entityType: 'alat',
        metadata: {'nama_alat': event.alat.namaAlat},
      );
      add(RefreshAlat());
    } catch (e) {
      emit(AlatError(message: e.toString()));
      add(RefreshAlat());
    }
  }  Future<void> _onUpdateAlat(UpdateAlat event, Emitter<AlatState> emit) async {
    try {
      await _repository.updateAlat(event.alat.id, event.alat);
      _auditService.logAction(
        actionType: 'UPDATE',
        entityType: 'alat',
        entityId: event.alat.id,
      );
      add(RefreshAlat());
    } catch (e) {
      emit(AlatError(message: e.toString()));
      add(RefreshAlat());
    }
  }  Future<void> _onDeleteAlat(DeleteAlat event, Emitter<AlatState> emit) async {
    try {
      await _repository.deleteAlat(event.id);
      _auditService.logAction(
        actionType: 'DELETE',
        entityType: 'alat',
        entityId: event.id,
      );
      add(RefreshAlat());
    } catch (e) {
      emit(AlatError(message: e.toString()));
      add(RefreshAlat());
    }
  }
}
