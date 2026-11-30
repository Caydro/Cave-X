import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository repository;

  AuthCubit({required this.repository}) : super(AuthInitial());

  @override
  void emit(AuthState state) {
    if (!isClosed) {
      super.emit(state);
    }
  }

  Future<void> checkAuthStatus() async {
    emit(AuthLoading());
    try {
      final user = await repository.checkAuthStatus();
      if (user != null) {
        emit(Authenticated(user));
      } else {
        emit(Unauthenticated());
      }
    } catch (e) {
      emit(Unauthenticated());
    }
  }

  Future<void> login({
    required String login,
    required String password,
  }) async {
    emit(AuthLoading());
    try {
      final user = await repository.login(login: login, password: password);
      emit(Authenticated(user));
    } on Failure catch (e) {
      emit(AuthError(e.message));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
  }) async {
    emit(AuthLoading());
    try {
      final user = await repository.register(
        name: name,
        email: email,
        phone: phone,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );
      emit(Authenticated(user));
    } on Failure catch (e) {
      emit(AuthError(e.message));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> sendOtp({
    required String identifier,
    String purpose = 'verification',
  }) async {
    emit(AuthLoading());
    try {
      await repository.sendOtp(identifier: identifier, purpose: purpose);
      emit(OtpSent(identifier: identifier, purpose: purpose));
    } on Failure catch (e) {
      emit(AuthError(e.message));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> verifyOtp({
    required String identifier,
    required String code,
    String purpose = 'verification',
  }) async {
    emit(AuthLoading());
    try {
      final verified = await repository.verifyOtp(
        identifier: identifier,
        code: code,
        purpose: purpose,
      );

      if (verified) {
        emit(OtpVerified(identifier));
      } else {
        emit(const AuthError('Verification code is invalid or expired'));
      }
    } on Failure catch (e) {
      emit(AuthError(e.message));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> forgotPassword({required String identifier}) async {
    emit(AuthLoading());
    try {
      await repository.forgotPassword(identifier: identifier);
      emit(OtpSent(identifier: identifier, purpose: 'password_reset'));
    } on Failure catch (e) {
      emit(AuthError(e.message));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> resetPassword({
    required String identifier,
    required String code,
    required String password,
    required String passwordConfirmation,
  }) async {
    emit(AuthLoading());
    try {
      await repository.resetPassword(
        identifier: identifier,
        code: code,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );
      emit(PasswordResetSuccess());
    } on Failure catch (e) {
      emit(AuthError(e.message));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> updateProfile({
    required String name,
    required String email,
    required String phone,
  }) async {
    final previousState = state;
    emit(AuthLoading());
    try {
      final updatedUser = await repository.updateProfile(
        name: name,
        email: email,
        phone: phone,
      );
      emit(Authenticated(updatedUser));
    } on Failure catch (e) {
      emit(AuthError(e.message));
      if (previousState is Authenticated) {
        emit(previousState);
      }
    } catch (e) {
      emit(AuthError(e.toString()));
      if (previousState is Authenticated) {
        emit(previousState);
      }
    }
  }

  Future<void> updatePassword({
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    final previousState = state;
    emit(AuthLoading());
    try {
      await repository.updatePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
        newPasswordConfirmation: newPasswordConfirmation,
      );
      emit(const PasswordChangeSuccess());
      if (previousState is Authenticated) {
        emit(previousState);
      }
    } on Failure catch (e) {
      emit(AuthError(e.message));
      if (previousState is Authenticated) {
        emit(previousState);
      }
    } catch (e) {
      emit(AuthError(e.toString()));
      if (previousState is Authenticated) {
        emit(previousState);
      }
    }
  }

  Future<void> logout() async {
    emit(AuthLoading());
    await repository.logout();
    emit(Unauthenticated());
  }

  Future<void> deleteAccount() async {
    emit(AuthLoading());
    try {
      await repository.deleteAccount();
      emit(Unauthenticated());
    } on Failure catch (e) {
      emit(AuthError(e.message));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }
}
