class ApiConfig {
  ApiConfig._();

  static const String baseHost = 'https://appabsensi.mobileprojp.com';
  static const String baseUrl = '$baseHost/api';

  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  static const Map<String, String> defaultHeaders = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };
}
