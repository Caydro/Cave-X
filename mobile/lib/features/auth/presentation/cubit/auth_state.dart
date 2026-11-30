import 'package:equatable/equatable.dart';
import '../../domain/entities/user_entity.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class Authenticated extends AuthState {
  final UserEntity user;

  const Authenticated(this.user);

  @override
  List<Object?> get props => [user];
}

class Unauthenticated extends AuthState {}

class OtpSent extends AuthState {
  final String identifier;
  final String purpose;

  const OtpSent({required this.identifier, required this.purpose});

  @override
  List<Object?> get props => [identifier, purpose];
}

class OtpVerified extends AuthState {
  final String identifier;

  const OtpVerified(this.identifier);

  @override
  List<Object?> get props => [identifier];
}

class PasswordResetSuccess extends AuthState {}

class ProfileUpdateSuccess extends AuthState {
  final UserEntity user;
  const ProfileUpdateSuccess(this.user);

  @override
  List<Object?> get props => [user];
}

class PasswordChangeSuccess extends AuthState {
  final String message;
  const PasswordChangeSuccess([this.message = 'Password changed successfully']);

  @override
  List<Object?> get props => [message];
}

class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object?> get props => [message];
}
