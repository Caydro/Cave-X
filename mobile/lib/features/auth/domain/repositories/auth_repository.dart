import '../../domain/entities/user_entity.dart';

abstract class AuthRepository {
  Future<UserEntity> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
  });

  Future<UserEntity> login({
    required String login,
    required String password,
  });

  Future<void> sendOtp({
    required String identifier,
    String purpose = 'verification',
  });

  Future<bool> verifyOtp({
    required String identifier,
    required String code,
    String purpose = 'verification',
  });

  Future<void> forgotPassword({required String identifier});

  Future<void> resetPassword({
    required String identifier,
    required String code,
    required String password,
    required String passwordConfirmation,
  });

  Future<UserEntity?> checkAuthStatus();

  Future<UserEntity> updateProfile({
    required String name,
    required String email,
    required String phone,
  });

  Future<void> updatePassword({
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  });

  Future<void> logout();

  Future<void> deleteAccount();
}
