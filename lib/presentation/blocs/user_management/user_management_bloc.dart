import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../domain/models/user_profile.dart';
import '../../../../domain/repositories/user_management_repository.dart';
import '../../../../domain/services/audit_service.dart';
import 'user_management_event.dart';
import 'user_management_state.dart';class UserManagementBloc
    extends Bloc<UserManagementEvent, UserManagementState> {
  final UserManagementRepository _repository;
  final AuditService _auditService = AuditService();  UserManagementBloc({required UserManagementRepository repository})
    : _repository = repository,
      super(UserManagementInitial()) {
    on<LoadUsers>(_onLoadUsers);
    on<RefreshUsers>(_onRefreshUsers);
    on<UpdateUserRole>(_onUpdateUserRole);
    on<ToggleUserActive>(_onToggleUserActive);
  }  Future<void> _onLoadUsers(
    LoadUsers event,
    Emitter<UserManagementState> emit,
  ) async {
    emit(UserManagementLoading());
    try {
      final users = await _repository.getUsers();
      emit(UserManagementLoaded(users: users));
    } catch (e) {
      emit(UserManagementError(message: e.toString()));
    }
  }  Future<void> _onRefreshUsers(
    RefreshUsers event,
    Emitter<UserManagementState> emit,
  ) async {
    // Digunakan untuk background refresh tanpa menampilkan layar loading penuh
    try {
      final users = await _repository.getUsers();
      emit(UserManagementLoaded(users: users));
    } catch (e) {
      emit(
        UserManagementError(
          message: "Gagal menarik data terbaru: \${e.toString()}",
        ),
      );
    }
  }  Future<void> _onUpdateUserRole(
    UpdateUserRole event,
    Emitter<UserManagementState> emit,
  ) async {
    final currentState = state;
    if (currentState is! UserManagementLoaded) return;    final List<UserProfile> currentUsers = List.from(currentState.users);    // Keamanan 1: Jika user mengganti role "admin" menjadi peran lain (non-admin),
    // kita harus pastikan ada > 1 admin yang tersisa.
    final targetUserIndex = currentUsers.indexWhere(
      (u) => u.id == event.userId,
    );
    if (targetUserIndex == -1) return;    final targetUser = currentUsers[targetUserIndex];    if (targetUser.role == 'admin' && event.newRole != 'admin') {
      final adminCount = currentUsers
          .where((u) => u.role == 'admin' && u.isActive)
          .length;
      if (adminCount <= 1) {
        emit(
          const UserManagementError(
            message:
                "Sistem membutuhkan setidaknya 1 admin aktif. Aksi ditolak.",
          ),
        );
        // Kembali pancarkan Loaded state lama
        emit(UserManagementLoaded(users: currentUsers));
        return;
      }
    }    try {
      await _repository.updateUserRole(event.userId, event.newRole);      _auditService.logAction(
        actionType: 'UPDATE_ROLE',
        entityType: 'user',
        entityId: event.userId,
        metadata: {'new_role': event.newRole},
      );      // Update Mutasi Lokal (Optimistic UI Update)
      currentUsers[targetUserIndex] = targetUser.copyWith(role: event.newRole);
      emit(UserManagementLoaded(users: currentUsers));      // Bisa panggil (RefreshUsers) jika ingin re-fetch data asli dari server,
      // tetapi update optimistik cukup jika repository tidak eror.
    } catch (e) {
      emit(UserManagementError(message: e.toString()));
      emit(UserManagementLoaded(users: currentUsers));
    }
  }  Future<void> _onToggleUserActive(
    ToggleUserActive event,
    Emitter<UserManagementState> emit,
  ) async {
    final currentState = state;
    if (currentState is! UserManagementLoaded) return;    final currentUserId = Supabase.instance.client.auth.currentUser?.id;    // Keamanan 2: Admin tidak boleh men-disable dirinya sendiri
    if (event.userId == currentUserId && !event.isActive) {
      emit(
        const UserManagementError(
          message: "Anda tidak dapat menonaktifkan akun Anda sendiri.",
        ),
      );
      return;
    }    final List<UserProfile> currentUsers = List.from(currentState.users);
    final targetUserIndex = currentUsers.indexWhere(
      (u) => u.id == event.userId,
    );
    if (targetUserIndex == -1) return;    final targetUser = currentUsers[targetUserIndex];    // Keamanan 3: Cek setidaknya ada 1 admin aktif sebelum non-aktifkan user admin
    if (targetUser.role == 'admin' && !event.isActive) {
      final adminCount = currentUsers
          .where((u) => u.role == 'admin' && u.isActive)
          .length;
      if (adminCount <= 1) {
        emit(
          const UserManagementError(
            message:
                "Sistem membutuhkan setidaknya 1 admin aktif. Aksi ditolak.",
          ),
        );
        emit(UserManagementLoaded(users: currentUsers));
        return;
      }
    }    try {
      await _repository.toggleUserActive(event.userId, event.isActive);      _auditService.logAction(
        actionType: 'TOGGLE_ACCESS',
        entityType: 'user',
        entityId: event.userId,
        metadata: {'is_active': event.isActive},
      );      currentUsers[targetUserIndex] = targetUser.copyWith(
        isActive: event.isActive,
      );
      emit(UserManagementLoaded(users: currentUsers));
    } catch (e) {
      emit(UserManagementError(message: e.toString()));
      emit(UserManagementLoaded(users: currentUsers));
    }
  }
}
