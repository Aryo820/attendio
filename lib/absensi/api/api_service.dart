import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import '../models/absen.dart';
import '../models/training.dart';
import '../models/user.dart';
import '../services/storage_service.dart';
import '../utils/constants.dart';

typedef UnauthorizedCallback = Future<void> Function();

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class ApiResponse<T> {
  const ApiResponse({required this.message, required this.data});

  final String message;
  final T data;
}

class AuthResult {
  const AuthResult({
    required this.token,
    required this.user,
    required this.message,
  });

  final String token;
  final User user;
  final String message;
}

class ApiService {
  ApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const Duration _timeout = Duration(seconds: 20);

  static UnauthorizedCallback? onUnauthorized;

  static void setUnauthorizedCallback(UnauthorizedCallback callback) {
    onUnauthorized = callback;
  }

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final payload = await _request<Map<String, dynamic>>(
      'POST',
      '/login',
      body: {'email': email, 'password': password},
      auth: false,
    );

    return _authResultFromPayload(payload);
  }

  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
    required int batchId,
    required int trainingId,
    String jenisKelamin = 'L',
    String profilePhoto = '',
  }) async {
    final payload = await _request<Map<String, dynamic>>(
      'POST',
      '/register',
      body: {
        'name': name,
        'email': email,
        'password': password,
        'jenis_kelamin': jenisKelamin,
        'profile_photo': profilePhoto,
        'batch_id': batchId,
        'training_id': trainingId,
      },
      auth: false,
    );

    return _authResultFromPayload(payload);
  }

  Future<List<Training>> getTrainings() async {
    final payload = await _request<Map<String, dynamic>>(
      'GET',
      '/trainings',
      auth: false,
    );

    return _listFromData(
      payload['data'],
    ).map((item) => Training.fromJson(item)).toList();
  }

  Future<List<Batch>> getBatches() async {
    final payload = await _request<Map<String, dynamic>>('GET', '/batches');

    return _listFromData(
      payload['data'],
    ).map((item) => Batch.fromJson(item)).toList();
  }

  Future<User> getProfile() async {
    final payload = await _request<Map<String, dynamic>>('GET', '/profile');
    return User.fromJson(_mapFromData(payload['data']));
  }

  Future<User> updateProfile({required String name, String? email}) async {
    final body = <String, dynamic>{'name': name};
    if (email != null && email.trim().isNotEmpty) {
      body['email'] = email.trim();
    }

    final payload = await _request<Map<String, dynamic>>(
      'PUT',
      '/profile',
      body: body,
    );
    return User.fromJson(_mapFromData(payload['data']));
  }

  Future<String> updateProfilePhoto(String base64Photo) async {
    final payload = await _request<Map<String, dynamic>>(
      'PUT',
      '/profile/photo',
      body: {'profile_photo': base64Photo},
    );
    final data = _mapFromData(payload['data']);
    return data['profile_photo']?.toString() ?? '';
  }

  Future<Absen?> getTodayAbsen(DateTime date) async {
    final value = DateFormat('yyyy-MM-dd').format(date);
    final payload = await _request<Map<String, dynamic>>(
      'GET',
      '/absen/today',
      query: {'attendance_date': value},
    );
    final data = payload['data'];
    if (data == null) return null;
    return Absen.fromJson(_mapFromData(data));
  }

  Future<AbsenStats> getStats({
    required DateTime start,
    required DateTime end,
  }) async {
    final formatter = DateFormat('yyyy-MM-dd');
    final payload = await _request<Map<String, dynamic>>(
      'GET',
      '/absen/stats',
      query: {'start': formatter.format(start), 'end': formatter.format(end)},
    );

    return AbsenStats.fromJson(_mapFromData(payload['data']));
  }

  Future<List<Absen>> getHistory() async {
    final payload = await _request<Map<String, dynamic>>(
      'GET',
      '/absen/history',
    );

    return _listFromData(
      payload['data'],
    ).map((item) => Absen.fromJson(item)).toList();
  }

  Future<ApiResponse<Absen>> checkIn({
    required DateTime dateTime,
    required double latitude,
    required double longitude,
    required String address,
  }) async {
    final payload = await _request<Map<String, dynamic>>(
      'POST',
      '/absen/check-in',
      body: {
        'attendance_date': DateFormat('yyyy-MM-dd').format(dateTime),
        'check_in': DateFormat('HH:mm').format(dateTime),
        'check_in_lat': latitude,
        'check_in_lng': longitude,
        'check_in_address': address,
        'check_in_location': '$latitude,$longitude',
        'status': 'masuk',
      },
    );

    return ApiResponse(
      message: payload['message']?.toString() ?? 'Absen masuk berhasil',
      data: Absen.fromJson(_mapFromData(payload['data'])),
    );
  }

  Future<ApiResponse<Absen>> checkOut({
    required DateTime dateTime,
    required double latitude,
    required double longitude,
    required String address,
  }) async {
    final payload = await _request<Map<String, dynamic>>(
      'POST',
      '/absen/check-out',
      body: {
        'attendance_date': DateFormat('yyyy-MM-dd').format(dateTime),
        'check_out': DateFormat('HH:mm').format(dateTime),
        'check_out_lat': latitude,
        'check_out_lng': longitude,
        'check_out_address': address,
        'check_out_location': '$latitude,$longitude',
      },
    );

    return ApiResponse(
      message: payload['message']?.toString() ?? 'Absen pulang berhasil',
      data: Absen.fromJson(_mapFromData(payload['data'])),
    );
  }

  Future<ApiResponse<Absen>> submitIzin({
    required DateTime date,
    required String reason,
  }) async {
    final payload = await _request<Map<String, dynamic>>(
      'POST',
      '/izin',
      body: {
        'date': DateFormat('yyyy-MM-dd').format(date),
        'alasan_izin': reason,
      },
    );

    return ApiResponse(
      message: payload['message']?.toString() ?? 'Izin berhasil diajukan',
      data: Absen.fromJson(_mapFromData(payload['data'])),
    );
  }

  Future<T> _request<T>(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? query,
    bool auth = true,
  }) async {
    // Riwayat absensi adalah catatan kehadiran permanen dan tidak boleh dihapus
    // oleh siapa pun (termasuk admin). Blokir setiap upaya penghapusan data
    // absensi pada lapisan klien, baik disengaja maupun tidak.
    if (method.toUpperCase() == 'DELETE') {
      throw const ApiException(
        'Data riwayat absensi bersifat permanen dan tidak dapat dihapus.',
      );
    }

    final uri = Uri.parse(
      '${AppConstants.baseUrl}$path',
    ).replace(queryParameters: query);

    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };

    if (auth) {
      final token = await StorageService.getToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    try {
      final response = await _send(
        method,
        uri,
        headers,
        body,
      ).timeout(_timeout);
      final decoded = _decode(response.body);

      if (response.statusCode == 401) {
        await StorageService.clearAuthData();
        await onUnauthorized?.call();
        throw ApiException(
          _extractMessage(
            decoded,
            fallback: 'Sesi berakhir. Silakan login ulang.',
          ),
          statusCode: response.statusCode,
        );
      }

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ApiException(
          _extractMessage(decoded, fallback: 'Request gagal. Coba lagi.'),
          statusCode: response.statusCode,
        );
      }

      if (decoded is T) {
        return decoded;
      }

      throw const ApiException('Format respons API tidak sesuai.');
    } on TimeoutException {
      throw const ApiException(
        'Server tidak merespons. Periksa koneksi lalu coba lagi.',
      );
    } on SocketException {
      throw const ApiException('Tidak ada koneksi internet.');
    } on FormatException {
      throw const ApiException('Respons server tidak dapat dibaca.');
    } on http.ClientException {
      throw const ApiException('Gagal terhubung ke server.');
    }
  }

  Future<http.Response> _send(
    String method,
    Uri uri,
    Map<String, String> headers,
    Map<String, dynamic>? body,
  ) {
    final encodedBody = body == null ? null : jsonEncode(body);

    switch (method) {
      case 'GET':
        return _client.get(uri, headers: headers);
      case 'POST':
        return _client.post(uri, headers: headers, body: encodedBody);
      case 'PUT':
        return _client.put(uri, headers: headers, body: encodedBody);
      default:
        // Metode lain (termasuk DELETE) sengaja tidak didukung agar data
        // riwayat absensi tidak dapat dihapus dari sisi klien.
        throw ApiException('Method $method tidak didukung.');
    }
  }

  Object? _decode(String body) {
    if (body.isEmpty) return <String, dynamic>{};
    // Body non-JSON (mis. halaman HTML error 5xx) tidak boleh menutupi status
    // code. Kembalikan null agar penanganan status di _request tetap berjalan.
    try {
      return jsonDecode(body);
    } on FormatException {
      return null;
    }
  }

  String _extractMessage(Object? decoded, {required String fallback}) {
    if (decoded is Map<String, dynamic>) {
      final errors = decoded['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final firstValue = errors.values.first;
        if (firstValue is List && firstValue.isNotEmpty) {
          return firstValue.first.toString();
        }
        return firstValue.toString();
      }
      return decoded['message']?.toString() ?? fallback;
    }
    return fallback;
  }

  AuthResult _authResultFromPayload(Map<String, dynamic> payload) {
    final data = _mapFromData(payload['data']);
    final token = data['token']?.toString();
    if (token == null || token.isEmpty) {
      throw const ApiException('Token tidak ditemukan pada respons server.');
    }

    return AuthResult(
      token: token,
      user: User.fromJson(_mapFromData(data['user'])),
      message: payload['message']?.toString() ?? 'Berhasil',
    );
  }

  Map<String, dynamic> _mapFromData(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return <String, dynamic>{};
  }

  List<Map<String, dynamic>> _listFromData(Object? value) {
    if (value is List) {
      return value
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }
    return <Map<String, dynamic>>[];
  }
}
