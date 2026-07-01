import 'package:dio/dio.dart';

import '../config/api_config.dart';
import '../utils/shared_prefs.dart';

typedef UnauthorizedHandler = Future<void> Function();

class ApiService {
  ApiService._();

  static UnauthorizedHandler? onUnauthorized;

  static final Dio dio =
      Dio(
          BaseOptions(
            baseUrl: ApiConfig.baseUrl,
            connectTimeout: ApiConfig.connectTimeout,
            receiveTimeout: ApiConfig.receiveTimeout,
            headers: ApiConfig.defaultHeaders,
          ),
        )
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) async {
              final token = await SharedPrefs.getToken();

              if (token != null && token.isNotEmpty) {
                options.headers['Authorization'] = 'Bearer $token';
              }

              handler.next(options);
            },
            onError: (error, handler) async {
              if (error.response?.statusCode == 401) {
                await SharedPrefs.clearAuthData();
                await onUnauthorized?.call();
              }

              handler.next(error);
            },
          ),
        );

  static void setUnauthorizedHandler(UnauthorizedHandler handler) {
    onUnauthorized = handler;
  }
}
