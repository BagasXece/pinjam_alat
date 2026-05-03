import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/user_management/user_management_bloc.dart';
import '../../blocs/user_management/user_management_event.dart';
import '../../blocs/user_management/user_management_state.dart';
import '../../../../domain/models/user_profile.dart';class AdminUserManagementPage extends StatefulWidget {
  const AdminUserManagementPage({super.key});  @override
  State<AdminUserManagementPage> createState() =>
      _AdminUserManagementPageState();
}class _AdminUserManagementPageState extends State<AdminUserManagementPage> {
  @override
  void initState() {
    super.initState();
    context.read<UserManagementBloc>().add(LoadUsers());
  }  void _showErrorSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
  }  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Manajemen User"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<UserManagementBloc>().add(RefreshUsers());
            },
          ),
        ],
      ),
      body: BlocConsumer<UserManagementBloc, UserManagementState>(
        listener: (context, state) {
          if (state is UserManagementError) {
            _showErrorSnackBar(context, state.message);
          }
        },
        builder: (context, state) {
          if (state is UserManagementInitial ||
              state is UserManagementLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is UserManagementLoaded) {
            final users = state.users;            if (users.isEmpty) {
              return const Center(child: Text('Tidak ada data user.'));
            }            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: users.length,
              itemBuilder: (context, index) {
                final user = users[index];
                return _buildUserCard(context, user);
              },
            );
          } else if (state is UserManagementError) {
            // Walaupun diproses di listener, tetap sediakan fallback bila failed fetch perdana
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Gagal memuat: ${state.message}"),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () =>
                        context.read<UserManagementBloc>().add(LoadUsers()),
                    child: const Text("Coba Lagi"),
                  ),
                ],
              ),
            );
          }          return const SizedBox.shrink();
        },
      ),
    );
  }  Widget _buildUserCard(BuildContext context, UserProfile user) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: Theme.of(
                context,
              ).colorScheme.primary.withAlpha(25),
              child: Text(
                user.email.isNotEmpty ? user.email[0].toUpperCase() : '?',
                style: TextStyle(color: Theme.of(context).colorScheme.primary),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.email,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: _getRoleColor(user.role).withAlpha(25),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: _getRoleColor(user.role),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          user.role.toUpperCase(),
                          style: TextStyle(
                            fontSize: 10,
                            color: _getRoleColor(user.role),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        user.isActive ? "Aktif" : "Non-Aktif",
                        style: TextStyle(
                          fontSize: 12,
                          color: user.isActive
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Actions
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: user.role,
                    icon: const Icon(Icons.arrow_drop_down, size: 20),
                    items: const [
                      DropdownMenuItem(value: 'admin', child: Text('Admin')),
                      DropdownMenuItem(
                        value: 'petugas',
                        child: Text('Petugas'),
                      ),
                      DropdownMenuItem(
                        value: 'peminjam',
                        child: Text('Peminjam'),
                      ),
                    ],
                    onChanged: (newRole) {
                      if (newRole != null && newRole != user.role) {
                        context.read<UserManagementBloc>().add(
                          UpdateUserRole(userId: user.id, newRole: newRole),
                        );
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Switch(
                  value: user.isActive,
                  activeTrackColor: Theme.of(
                    context,
                  ).colorScheme.primary.withAlpha(128),
                  activeThumbColor: Theme.of(context).colorScheme.primary,
                  onChanged: (val) {
                    context.read<UserManagementBloc>().add(
                      ToggleUserActive(userId: user.id, isActive: val),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }  Color _getRoleColor(String role) {
    if (role == 'admin') return Colors.blue.shade800;
    if (role == 'petugas') return Colors.teal.shade700;
    return Colors.grey.shade600;
  }
}
