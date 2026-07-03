import '../../core/config/api_endpoints.dart';
import '../../core/network/dio_client.dart';
import '../../core/storage/token_storage.dart';
import '../models/auth_response.dart';
import '../models/user_model.dart';

/// Repository autentikasi: register, login, logout, lupa/reset password.
class AuthRepository {
  final DioClient _client;
  final TokenStorage _tokenStorage;

  AuthRepository(this._client, this._tokenStorage);

  Future<AuthResponse> register({
    required String name,
    required String email,
    required String password,
    required String jenisKelamin, // 'L' / 'P'
    required int batchId,
    required int trainingId,
    String profilePhoto = '',
  }) async {
    final data = await _client.post(ApiEndpoints.register, data: {
      'name': name,
      'email': email,
      'password': password,
      'jenis_kelamin': jenisKelamin,
      'profile_photo': profilePhoto,
      'batch_id': batchId,
      'training_id': trainingId,
    });
    final auth = AuthResponse.fromJson((data as Map).cast<String, dynamic>());
    await _tokenStorage.saveToken(auth.token);
    return auth;
  }

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final data = await _client.post(ApiEndpoints.login, data: {
      'email': email,
      'password': password,
    });
    final auth = AuthResponse.fromJson((data as Map).cast<String, dynamic>());
    await _tokenStorage.saveToken(auth.token);
    return auth;
  }

  Future<void> logout() => _tokenStorage.clear();

  Future<bool> isLoggedIn() => _tokenStorage.hasToken();

  Future<String> forgotPassword(String email) async {
    final res = await _client.raw('POST', ApiEndpoints.forgotPassword, data: {
      'email': email,
    });
    return (res['message'] ?? 'OTP dikirim') as String;
  }

  Future<String> resetPassword({
    required String email,
    required String otp,
    required String password,
  }) async {
    final res = await _client.raw('POST', ApiEndpoints.resetPassword, data: {
      'email': email,
      'otp': otp,
      'password': password,
    });
    return (res['message'] ?? 'Password diperbarui') as String;
  }

  /// Registrasi mengembalikan user; dipakai bila perlu langsung menampilkan.
  UserModel userFromAuth(AuthResponse auth) => auth.user;
}
