import 'package:equatable/equatable.dart';abstract class AuthState extends Equatable {
  const AuthState();  @override
  List<Object?> get props => [];
}class AuthInitial extends AuthState {}class AuthLoading extends AuthState {}class Authenticated extends AuthState {
  final String userId;
  final String email;
  final String role;  const Authenticated({
    required this.userId,
    required this.email,
    required this.role,
  });  @override
  List<Object?> get props => [userId, email, role];
}class Unauthenticated extends AuthState {}class AuthError extends AuthState {
  final String message;  const AuthError({required this.message});  @override
  List<Object?> get props => [message];
}
