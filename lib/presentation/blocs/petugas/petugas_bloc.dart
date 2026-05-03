import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../domain/repositories/petugas_repository.dart';
import '../../../../domain/services/audit_service.dart';
import 'petugas_event.dart';
import 'petugas_state.dart';class PetugasBloc extends Bloc<PetugasEvent, PetugasState> {
  final PetugasRepository _repository;
  final AuditService _auditService = AuditService();  PetugasBloc({required PetugasRepository repository})
    : _repository = repository,
      super(PetugasInitial()) {
    on<LoadDashboardPetugas>(_onLoadDashboard);
    on<ApprovePeminjaman>(_onApprove);
    on<RejectPeminjaman>(_onReject);
    on<ProcessPengembalian>(_onProcessPengembalian);
  }  Future<void> _onLoadDashboard(
    LoadDashboardPetugas event,
    Emitter<PetugasState> emit,
  ) async {
    emit(PetugasLoading());
    try {
      final pendingRaw = await _repository.getPendingPeminjaman();
      final riwayatRaw = await _repository.getRiwayatPeminjaman();
      emit(
        PetugasLoaded(
          pendingPeminjaman: pendingRaw,
          riwayatPeminjaman: riwayatRaw,
        ),
      );
    } catch (e) {
      emit(PetugasError(message: e.toString()));
    }
  }  Future<void> _onApprove(
    ApprovePeminjaman event,
    Emitter<PetugasState> emit,
  ) async {
    try {
      // transisi via State Machine (hanya 'diajukan' -> 'disetujui')
      await _repository.updateStatus(
        event.peminjamanId,
        'diajukan',
        'disetujui',
      );
      _auditService.logAction(
        actionType: 'APPROVE',
        entityType: 'peminjaman',
        entityId: event.peminjamanId,
      );
      add(LoadDashboardPetugas());
    } catch (e) {
      emit(PetugasError(message: e.toString()));
      add(LoadDashboardPetugas());
    }
  }  Future<void> _onReject(
    RejectPeminjaman event,
    Emitter<PetugasState> emit,
  ) async {
    try {
      // transisi via State Machine (hanya 'diajukan' -> 'ditolak')
      await _repository.updateStatus(event.peminjamanId, 'diajukan', 'ditolak');
      _auditService.logAction(
        actionType: 'REJECT',
        entityType: 'peminjaman',
        entityId: event.peminjamanId,
      );
      add(LoadDashboardPetugas());
    } catch (e) {
      emit(PetugasError(message: e.toString()));
      add(LoadDashboardPetugas());
    }
  }  Future<void> _onProcessPengembalian(
    ProcessPengembalian event,
    Emitter<PetugasState> emit,
  ) async {
    try {
      // transisi via State Machine (Hanya 'disetujui' ke 'dipinjam') ATAU
      // bisa juga pengembalian manual dari dipinjam ke dikembalikan.
      // Sesuai rules:
      // DISETUJUI -> DIPINJAM  (Alat diambil)
      // Wait, 'ProcessPengembalian' di prompt petugas artinya petugas yg proses pengembalian?
      // Petugas mengubah 'disetujui' jadi 'dipinjam' jika alat diambil.      // Karena method ini untuk "Proses", mari kita baca db statusnya untuk menaikkannya secara dinamis:
      // Karena _repository hanya support passing 'expectedStatus', kita delegasi pengecekan ini:
      // Kita asumsikan event ini memproses: DISETUJUI -> DIPINJAM.
      // (Sedangkan peminjam akan merubah DIPINJAM -> DIKEMBALIKAN)      // Perintah prompt: "Petugas dapat: memproses pengembalian alat."
      // Peminjam dapat: "melakukan pengembalian alat."
      // Sepertinya petugaslah yg memvalidasi pengembalian secara final?
      // Akan tetapi Peminjam "Melakukan pengembalian alat" (DIPINJAM -> DIKEMBALIKAN).
      // Mari asumsikan "ProcessPengembalian" adalah merubah DISETUJUI -> DIPINJAM (petugas mencatat alat dserahkan).
      // Wait, let's call it _onRequestHandover
      await _repository.updateStatus(
        event.peminjamanId,
        'disetujui',
        'dipinjam',
      );
      _auditService.logAction(
        actionType: 'HANDOVER',
        entityType: 'peminjaman',
        entityId: event.peminjamanId,
        metadata: {'status': 'dipinjam'},
      );
      add(LoadDashboardPetugas());
    } catch (e) {
      emit(
        PetugasError(
          message: "Gagal memproses alat keluar/masuk: \${e.toString()}",
        ),
      );
      add(LoadDashboardPetugas());
    }
  }
}
