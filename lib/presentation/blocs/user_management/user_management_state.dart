import 'package:equatable/equatable.dart';
import '../../../../domain/models/user_profile.dart';abstract class UserManagementState extends Equatable {
  const UserManagementState();  @override
  List<Object?> get props => [];
}class UserManagementInitial extends UserManagementState {}class UserManagementLoading extends UserManagementState {}class UserManagementLoaded extends UserManagementState {
  final List<UserProfile> users;  const UserManagementLoaded({required this.users});  @override
  List<Object?> get props => [users];
}class UserManagementError extends UserManagementState {
  final String message;  const UserManagementError({required this.message});  @override
  List<Object?> get props => [message];
}
