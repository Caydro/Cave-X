import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final SecureStorageService secureStorage;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.secureStorage,
  });

  @override
  Future<UserEntity> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final result = await remoteDataSource.register(
        name: name,
        email: email,
        phone: phone,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );

      await secureStorage.saveAuthToken(result.token);
      return result.user;
    } on ServerException catch (e) {
      throw ServerFailure(e.message, e.statusCode);
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<UserEntity> login({
    required String login,
    required String password,
  }) async {
    try {
      final result = await remoteDataSource.login(
        login: login,
        password: password,
      );

      await secureStorage.saveAuthToken(result.token);
      return result.user;
    } on ServerException catch (e) {
      throw ServerFailure(e.message, e.statusCode);
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<void> sendOtp({
    required String identifier,
    String purpose = 'verification',
  }) async {
    try {
      await remoteDataSource.sendOtp(identifier: identifier, purpose: purpose);
    } on ServerException catch (e) {
      throw ServerFailure(e.message, e.statusCode);
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<bool> verifyOtp({
    required String identifier,
    required String code,
    String purpose = 'verification',
  }) async {
    try {
      return await remoteDataSource.verifyOtp(
        identifier: identifier,
        code: code,
        purpose: purpose,
      );
    } on ServerException catch (e) {
      throw ServerFailure(e.message, e.statusCode);
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<void> forgotPassword({required String identifier}) async {
    try {
      await remoteDataSource.forgotPassword(identifier: identifier);
    } on ServerException catch (e) {
      throw ServerFailure(e.message, e.statusCode);
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<void> resetPassword({
    required String identifier,
    required String code,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      await remoteDataSource.resetPassword(
        identifier: identifier,
        code: code,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );
    } on ServerException catch (e) {
      throw ServerFailure(e.message, e.statusCode);
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<UserEntity?> checkAuthStatus() async {
    final token = await secureStorage.getAuthToken();
    if (token == null || token.isEmpty) {
      return null;
    }

    try {
      return await remoteDataSource.getMe();
    } catch (e) {
      // If token expired or invalid, clear token
      await secureStorage.deleteAuthToken();
      return null;
    }
  }

  @override
  Future<UserEntity> updateProfile({
    required String name,
    required String email,
    required String phone,
  }) async {
    try {
      final user = await remoteDataSource.updateProfile(
        name: name,
        email: email,
        phone: phone,
      );
      return user;
    } on ServerException catch (e) {
      throw ServerFailure(e.message, e.statusCode);
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<void> updatePassword({
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    try {
      await remoteDataSource.updatePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
        newPasswordConfirmation: newPasswordConfirmation,
      );
    } on ServerException catch (e) {
      throw ServerFailure(e.message, e.statusCode);
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<void> logout() async {
    try {
      await remoteDataSource.logout();
    } catch (_) {
      // Ignore remote errors on logout to allow local wipe
    } finally {
      await secureStorage.deleteAuthToken();
    }
  }

  @override
  Future<void> deleteAccount() async {
    try {
      await remoteDataSource.deleteAccount();
    } finally {
      await secureStorage.deleteAuthToken();
    }
  }
}
