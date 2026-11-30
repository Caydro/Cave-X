import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  final FlutterSecureStorage _storage;

  SecureStorageService({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(
                encryptedSharedPreferences: true,
                resetOnError: true,
              ),
              iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
            );

  static const String keyAuthToken = 'auth_token';
  static const String keyRefreshToken = 'refresh_token';
  static const String keyGuestId = 'guest_id';
  static const String keyUserLocale = 'user_locale';
  static const String keyThemeMode = 'theme_mode';

  Future<void> saveAuthToken(String token) async {
    await _storage.write(key: keyAuthToken, value: token);
  }

  Future<String?> getAuthToken() async {
    return await _storage.read(key: keyAuthToken);
  }

  Future<void> deleteAuthToken() async {
    await _storage.delete(key: keyAuthToken);
  }

  Future<void> saveGuestId(String guestId) async {
    await _storage.write(key: keyGuestId, value: guestId);
  }

  Future<String?> getGuestId() async {
    return await _storage.read(key: keyGuestId);
  }

  Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}
