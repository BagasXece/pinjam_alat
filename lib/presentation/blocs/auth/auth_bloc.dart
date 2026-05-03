import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;
import '../../../domain/repositories/auth_repository.dart';
import '../../../domain/services/audit_service.dart';
import 'auth_event.dart';
import 'auth_state.dart';class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;
  final AuditService _auditService = AuditService();  AuthBloc({required AuthRepository authRepository})
    : _authRepository = authRepository,
      super(AuthInitial()) {
    on<AppStarted>(_onAppStarted);
    on<LoginRequested>(_onLoginRequested);
    on<LogoutRequested>(_onLogoutRequested);
  }  Future<void> _onAppStarted(AppStarted event, Emitter<AuthState> emit) async {
    try {
      final session = Supabase.instance.client.auth.currentSession;
      if (session != null) {
        final user = session.user;
        final role = await _authRepository.getUserRole(user.id);
        emit(
          Authenticated(userId: user.id, email: user.email ?? '', role: role),
        );
      } else {
        emit(Unauthenticated());
      }
    } catch (_) {
      emit(
        Unauthenticated(),
      ); // Jika terjadi error saat fetch session/role (misal koneksi)
    }
  }  Future<void> _onLoginRequested(
    LoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final session = await _authRepository.signInWithEmailPassword(
        event.email,
        event.password,
      );      if (session != null) {
        final user = session.user;
        final role = await _authRepository.getUserRole(user.id);
        _auditService.logAction(actionType: 'LOGIN', entityType: 'sistem');
        emit(
          Authenticated(userId: user.id, email: user.email ?? '', role: role),
        );
      } else {
        emit(const AuthError(message: "Login gagal. Session tidak ditemukan."));
      }
    } on AuthException catch (e) {
      emit(AuthError(message: e.message));
      emit(Unauthenticated());
    } catch (e) {
      emit(AuthError(message: "Terjadi kesalahan: \${e.toString()}"));
      emit(Unauthenticated());
    }
  }  Future<void> _onLogoutRequested(
    LogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      await _auditService.logAction(actionType: 'LOGOUT', entityType: 'sistem');
      await _authRepository.signOut();
      emit(Unauthenticated());
    } catch (e) {
      emit(AuthError(message: "Gagal logout: \${e.toString()}"));
    }
  }
}
