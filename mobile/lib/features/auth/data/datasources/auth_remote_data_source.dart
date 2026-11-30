import '../../../../core/network/api_client.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<({UserModel user, String token})> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
  });

  Future<({UserModel user, String token})> login({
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

  Future<UserModel> getMe();

  Future<UserModel> updateProfile({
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

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiClient apiClient;

  AuthRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<({UserModel user, String token})> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
  }) async {
    final response = await apiClient.post<Map<String, dynamic>>(
      '/auth/register',
      data: {
        'name': name,
        'email': email,
        'phone': phone,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
    );

    final data = response.data?['data'] as Map<String, dynamic>;
    final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
    final token = data['token'] as String;

    return (user: user, token: token);
  }

  @override
  Future<({UserModel user, String token})> login({
    required String login,
    required String password,
  }) async {
    final response = await apiClient.post<Map<String, dynamic>>(
      '/auth/login',
      data: {
        'login': login,
        'password': password,
      },
    );

    final data = response.data?['data'] as Map<String, dynamic>;
    final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
    final token = data['token'] as String;

    return (user: user, token: token);
  }

  @override
  Future<void> sendOtp({
    required String identifier,
    String purpose = 'verification',
  }) async {
    await apiClient.post<Map<String, dynamic>>(
      '/auth/otp/send',
      data: {
        'identifier': identifier,
        'purpose': purpose,
      },
    );
  }

  @override
  Future<bool> verifyOtp({
    required String identifier,
    required String code,
    String purpose = 'verification',
  }) async {
    final response = await apiClient.post<Map<String, dynamic>>(
      '/auth/otp/verify',
      data: {
        'identifier': identifier,
        'code': code,
        'purpose': purpose,
      },
    );

    final data = response.data?['data'] as Map<String, dynamic>?;
    return data?['verified'] as bool? ?? false;
  }

  @override
  Future<void> forgotPassword({required String identifier}) async {
    await apiClient.post<Map<String, dynamic>>(
      '/auth/password/forgot',
      data: {'identifier': identifier},
    );
  }

  @override
  Future<void> resetPassword({
    required String identifier,
    required String code,
    required String password,
    required String passwordConfirmation,
  }) async {
    await apiClient.post<Map<String, dynamic>>(
      '/auth/password/reset',
      data: {
        'identifier': identifier,
        'code': code,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
    );
  }

  @override
  Future<UserModel> getMe() async {
    final response = await apiClient.get<Map<String, dynamic>>('/auth/me');
    final data = response.data?['data'] as Map<String, dynamic>;
    return UserModel.fromJson(data);
  }

  @override
  Future<UserModel> updateProfile({
    required String name,
    required String email,
    required String phone,
  }) async {
    final response = await apiClient.put<Map<String, dynamic>>(
      '/auth/profile',
      data: {
        'name': name,
        'email': email,
        'phone': phone,
      },
    );
    final data = response.data?['data'] as Map<String, dynamic>;
    return UserModel.fromJson(data['user'] as Map<String, dynamic>);
  }

  @override
  Future<void> updatePassword({
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    await apiClient.put<Map<String, dynamic>>(
      '/auth/password',
      data: {
        'current_password': currentPassword,
        'password': newPassword,
        'password_confirmation': newPasswordConfirmation,
      },
    );
  }

  @override
  Future<void> logout() async {
    await apiClient.post<Map<String, dynamic>>('/auth/logout');
  }

  @override
  Future<void> deleteAccount() async {
    await apiClient.delete<Map<String, dynamic>>('/auth/account');
  }
}
