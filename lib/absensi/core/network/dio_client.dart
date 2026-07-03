import 'package:dio/dio.dart';

import '../config/app_constants.dart';
import '../storage/token_storage.dart';
import 'api_exception.dart';

/// Wrapper Dio dengan interceptor token & penanganan error terpusat.
class DioClient {
  final Dio dio;
  final TokenStorage _tokenStorage;

  /// Dipanggil saat menerima 401 agar layer atas bisa force logout.
  void Function()? onUnauthorized;

  DioClient(this._tokenStorage, {Dio? dioInstance})
      : dio = dioInstance ?? Dio() {
    dio.options
      ..baseUrl = AppConstants.baseUrl
      ..connectTimeout = const Duration(milliseconds: AppConstants.connectTimeoutMs)
      ..receiveTimeout = const Duration(milliseconds: AppConstants.receiveTimeoutMs)
      ..headers = {'Accept': 'application/json'};

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _tokenStorage.readToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (e, handler) {
          if (e.response?.statusCode == 401) {
            onUnauthorized?.call();
          }
          handler.next(e);
        },
      ),
    );
  }

  /// Ambil field `data` dari response pola `{ message, data }`.
  Future<dynamic> _unwrap(Future<Response> future) async {
    try {
      final res = await future;
      final body = res.data;
      if (body is Map && body.containsKey('data')) return body['data'];
      return body;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) =>
      _unwrap(dio.get(path, queryParameters: query));

  Future<dynamic> post(String path, {Object? data}) =>
      _unwrap(dio.post(path, data: data));

  Future<dynamic> put(String path, {Object? data}) =>
      _unwrap(dio.put(path, data: data));

  Future<dynamic> delete(String path) => _unwrap(dio.delete(path));

  /// Untuk endpoint yang butuh pesan (`message`) sekaligus data.
  Future<Map<String, dynamic>> raw(
    String method,
    String path, {
    Object? data,
    Map<String, dynamic>? query,
  }) async {
    try {
      final res = await dio.request(
        path,
        data: data,
        queryParameters: query,
        options: Options(method: method),
      );
      final body = res.data;
      if (body is Map<String, dynamic>) return body;
      return {'data': body};
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
