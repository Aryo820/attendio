import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../config/app_constants.dart';

/// Penyimpanan token autentikasi yang aman (flutter_secure_storage).
class TokenStorage {
  final FlutterSecureStorage _storage;

  TokenStorage([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  Future<void> saveToken(String token) =>
      _storage.write(key: AppConstants.tokenKey, value: token);

  Future<String?> readToken() => _storage.read(key: AppConstants.tokenKey);

  Future<bool> hasToken() async => (await readToken())?.isNotEmpty ?? false;

  Future<void> clear() => _storage.delete(key: AppConstants.tokenKey);
}
