/// Konstanta global aplikasi absensi.
class AppConstants {
  AppConstants._();

  /// Base URL API. Tanpa trailing slash agar konsisten saat digabung path.
  static const String baseUrl = 'https://appabsensi.mobileprojp.com';

  /// Timeout koneksi & response (milidetik).
  static const int connectTimeoutMs = 20000;
  static const int receiveTimeoutMs = 20000;

  /// Key penyimpanan.
  static const String tokenKey = 'auth_token';
  static const String userKey = 'auth_user';
}
