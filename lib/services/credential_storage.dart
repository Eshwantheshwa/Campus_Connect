import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class CredentialStorage {
  static const _emailKey = 'saved_email';
  static const _passwordKey = 'saved_password';
  static const _rememberMeKey = 'saved_remember_me';

  final FlutterSecureStorage _storage;

  CredentialStorage([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  Future<void> saveCredentials({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    await _storage.write(key: _emailKey, value: email);
    await _storage.write(key: _passwordKey, value: password);
    await _storage.write(key: _rememberMeKey, value: rememberMe ? 'true' : 'false');
  }

  Future<Map<String, String>?> loadCredentials() async {
    final email = await _storage.read(key: _emailKey);
    final password = await _storage.read(key: _passwordKey);
    final remember = await _storage.read(key: _rememberMeKey);
    if (email == null || password == null || remember == null) {
      return null;
    }
    return {
      'email': email,
      'password': password,
      'rememberMe': remember,
    };
  }

  Future<void> clearCredentials() async {
    await _storage.delete(key: _emailKey);
    await _storage.delete(key: _passwordKey);
    await _storage.delete(key: _rememberMeKey);
  }
}
