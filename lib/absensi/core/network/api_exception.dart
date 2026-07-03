import 'package:dio/dio.dart';

/// Exception terpusat untuk error jaringan/API.
///
/// Menyederhanakan [DioException] menjadi pesan yang bisa ditampilkan ke user
/// sekaligus menyimpan [statusCode] agar bisa ditangani spesifik (401/409/422).
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic data;

  ApiException(this.message, {this.statusCode, this.data});

  /// Apakah error karena token tidak valid / tidak ada.
  bool get isUnauthorized => statusCode == 401;

  /// Apakah error konflik (mis. "sudah absen hari ini").
  bool get isConflict => statusCode == 409;

  /// Apakah error validasi input.
  bool get isValidation => statusCode == 422;

  factory ApiException.fromDio(DioException e) {
    final response = e.response;
    final statusCode = response?.statusCode;

    // Timeout / koneksi.
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ApiException('Koneksi timeout, coba lagi.',
            statusCode: statusCode);
      case DioExceptionType.connectionError:
        return ApiException('Tidak dapat terhubung ke server.',
            statusCode: statusCode);
      default:
        break;
    }

    String message = 'Terjadi kesalahan. Coba lagi.';
    final body = response?.data;
    if (body is Map) {
      // Pola response API: { message, data }.
      if (body['message'] is String && (body['message'] as String).isNotEmpty) {
        message = body['message'] as String;
      }
      // Kumpulkan pesan validasi bila ada (Laravel: { errors: {...} }).
      final errors = body['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        if (first is List && first.isNotEmpty) {
          message = first.first.toString();
        }
      }
    }
    return ApiException(message, statusCode: statusCode, data: body);
  }

  @override
  String toString() => message;
}
