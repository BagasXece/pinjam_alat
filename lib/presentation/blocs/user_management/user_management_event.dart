import 'package:equatable/equatable.dart';abstract class UserManagementEvent extends Equatable {
  const UserManagementEvent();  @override
  List<Object?> get props => [];
}class LoadUsers extends UserManagementEvent {}class UpdateUserRole extends UserManagementEvent {
  final String userId;
  final String newRole;  const UpdateUserRole({required this.userId, required this.newRole});  @override
  List<Object?> get props => [userId, newRole];
}class ToggleUserActive extends UserManagementEvent {
  final String userId;
  final bool isActive;  const ToggleUserActive({required this.userId, required this.isActive});  @override
  List<Object?> get props => [userId, isActive];
}class RefreshUsers extends UserManagementEvent {}
