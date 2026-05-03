import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../domain/repositories/kategori_repository.dart';
import '../../../../domain/services/audit_service.dart';
import 'kategori_event.dart';
import 'kategori_state.dart';class KategoriBloc extends Bloc<KategoriEvent, KategoriState> {
  final KategoriRepository _repository;
  final AuditService _auditService = AuditService();  KategoriBloc({required KategoriRepository repository})
    : _repository = repository,
      super(KategoriInitial()) {
    on<LoadKategori>(_onLoadKategori);
    on<RefreshKategori>(_onRefreshKategori);
    on<CreateKategori>(_onCreateKategori);
    on<CreateSubKategori>(_onCreateSubKategori);
    on<UpdateKategori>(_onUpdateKategori);
    on<UpdateSubKategori>(_onUpdateSubKategori);
    on<DeleteKategori>(_onDeleteKategori);
  }  Future<void> _onLoadKategori(
    LoadKategori event,
    Emitter<KategoriState> emit,
  ) async {
    emit(KategoriLoading());
    try {
      final data = await _repository.getKategoriWithSub();
      emit(KategoriLoaded(kategoriList: data));
    } catch (e) {
      emit(KategoriError(message: e.toString()));
    }
  }  Future<void> _onRefreshKategori(
    RefreshKategori event,
    Emitter<KategoriState> emit,
  ) async {
    try {
      final data = await _repository.getKategoriWithSub();
      emit(KategoriLoaded(kategoriList: data));
    } catch (e) {
      emit(KategoriError(message: "Gagal menyegarkan data: \${e.toString()}"));
    }
  }  Future<void> _onCreateKategori(
    CreateKategori event,
    Emitter<KategoriState> emit,
  ) async {
    try {
      await _repository.createKategori(event.nama);
      _auditService.logAction(
        actionType: 'CREATE',
        entityType: 'kategori',
        metadata: {'nama': event.nama},
      );
      add(RefreshKategori());
    } catch (e) {
      emit(KategoriError(message: e.toString()));
      add(RefreshKategori());
    }
  }  Future<void> _onCreateSubKategori(
    CreateSubKategori event,
    Emitter<KategoriState> emit,
  ) async {
    try {
      await _repository.createSubKategori(event.kategoriId, event.nama);
      _auditService.logAction(
        actionType: 'CREATE',
        entityType: 'sub_kategori',
        metadata: {'nama': event.nama},
      );
      add(RefreshKategori());
    } catch (e) {
      emit(KategoriError(message: e.toString()));
      add(RefreshKategori());
    }
  }  Future<void> _onUpdateKategori(
    UpdateKategori event,
    Emitter<KategoriState> emit,
  ) async {
    try {
      await _repository.updateKategori(event.id, event.nama);
      _auditService.logAction(
        actionType: 'UPDATE',
        entityType: 'kategori',
        entityId: event.id,
      );
      add(RefreshKategori());
    } catch (e) {
      emit(KategoriError(message: e.toString()));
      add(RefreshKategori());
    }
  }  Future<void> _onUpdateSubKategori(
    UpdateSubKategori event,
    Emitter<KategoriState> emit,
  ) async {
    try {
      await _repository.updateSubKategori(event.id, event.nama);
      _auditService.logAction(
        actionType: 'UPDATE',
        entityType: 'sub_kategori',
        entityId: event.id,
      );
      add(RefreshKategori());
    } catch (e) {
      emit(KategoriError(message: e.toString()));
      add(RefreshKategori());
    }
  }  Future<void> _onDeleteKategori(
    DeleteKategori event,
    Emitter<KategoriState> emit,
  ) async {
    try {
      await _repository.deleteKategori(event.id);
      _auditService.logAction(
        actionType: 'DELETE',
        entityType: 'kategori',
        entityId: event.id,
      );
      add(RefreshKategori());
    } catch (e) {
      emit(KategoriError(message: e.toString()));
      add(RefreshKategori());
    }
  }
}
