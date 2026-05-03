import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;
import 'package:flutter_bloc/flutter_bloc.dart';import 'core/constants/supabase_constants.dart';
import 'core/theme/app_theme.dart';
import 'domain/repositories/auth_repository.dart';
import 'domain/repositories/user_management_repository.dart';
import 'domain/repositories/alat_repository.dart';
import 'domain/repositories/kategori_repository.dart';
import 'domain/repositories/peminjaman_admin_repository.dart';
import 'domain/repositories/peminjam_repository.dart';
import 'domain/repositories/petugas_repository.dart';
import 'presentation/blocs/auth/auth_bloc.dart';
import 'presentation/blocs/auth/auth_event.dart';
import 'presentation/blocs/auth/auth_state.dart';
import 'presentation/blocs/user_management/user_management_bloc.dart';
import 'presentation/blocs/alat/alat_bloc.dart';
import 'presentation/blocs/kategori/kategori_bloc.dart';
import 'presentation/blocs/peminjaman_admin/peminjaman_admin_bloc.dart';
import 'presentation/blocs/peminjam/peminjam_bloc.dart';
import 'presentation/blocs/petugas/petugas_bloc.dart';
import 'presentation/blocs/audit/audit_bloc.dart';import 'presentation/pages/auth/login_page.dart';
import 'presentation/pages/dashboard/admin_dashboard_page.dart';
import 'presentation/pages/petugas/petugas_dashboard_page.dart';
import 'presentation/pages/peminjam/peminjam_dashboard_page.dart';void main() async {
  WidgetsFlutterBinding.ensureInitialized();  // Inisialisasi Supabase
  await Supabase.initialize(
    url: SupabaseConstants.supabaseUrl,
    anonKey: SupabaseConstants.supabaseAnonKey,
  );  runApp(const MyApp());
}class MyApp extends StatelessWidget {
  const MyApp({super.key});  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (context) => AuthRepository()),
        RepositoryProvider(create: (context) => UserManagementRepository()),
        RepositoryProvider(create: (context) => AlatRepository()),
        RepositoryProvider(create: (context) => KategoriRepository()),
        RepositoryProvider(create: (context) => PeminjamanAdminRepository()),
        RepositoryProvider(create: (context) => PeminjamRepository()),
        RepositoryProvider(create: (context) => PetugasRepository()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) =>
                AuthBloc(authRepository: context.read<AuthRepository>())
                  ..add(AppStarted()),
          ),
          BlocProvider(
            create: (context) => UserManagementBloc(
              repository: context.read<UserManagementRepository>(),
            ),
          ),
          BlocProvider(
            create: (context) =>
                AlatBloc(repository: context.read<AlatRepository>()),
          ),
          BlocProvider(
            create: (context) =>
                KategoriBloc(repository: context.read<KategoriRepository>()),
          ),
          BlocProvider(
            create: (context) => PeminjamanAdminBloc(
              repository: context.read<PeminjamanAdminRepository>(),
            ),
          ),
          BlocProvider(
            create: (context) =>
                PeminjamBloc(repository: context.read<PeminjamRepository>()),
          ),
          BlocProvider(
            create: (context) =>
                PetugasBloc(repository: context.read<PetugasRepository>()),
          ),
          BlocProvider(create: (context) => AuditBloc()),
        ],
        child: MaterialApp(
          title: 'Aplikasi Peminjaman',
          theme: AppTheme.lightTheme,
          home: const AuthGate(),
          debugShowCheckedModeBanner: false,
        ),
      ),
    );
  }
}class AuthGate extends StatelessWidget {
  const AuthGate({super.key});  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is AuthInitial || state is AuthLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        } else if (state is Authenticated) {
          // Role-based routing
          if (state.role.toLowerCase() == 'admin') {
            return const AdminDashboardPage();
          } else if (state.role.toLowerCase() == 'petugas') {
            return const PetugasDashboardPage();
          } else if (state.role.toLowerCase() == 'peminjam') {
            return const PeminjamDashboardPage();
          } else {
            // Fallback (jika role aneh atau tidak tertangani)
            return Scaffold(
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Role tidak dikenal."),
                    ElevatedButton(
                      onPressed: () {
                        context.read<AuthBloc>().add(LogoutRequested());
                      },
                      child: const Text('Logout'),
                    ),
                  ],
                ),
              ),
            );
          }
        }        // Tampilkan halaman Login untuk status Unauthenticated atau AuthError
        return const LoginPage();
      },
    );
  }
}
