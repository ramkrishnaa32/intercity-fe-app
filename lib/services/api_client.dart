import 'package:dio/dio.dart';

import '../config/api_config.dart';
import 'token_storage.dart';

/// Builds the shared [Dio] instance for the app and installs an
/// interceptor that attaches the bearer token (if present) to every
/// outgoing request.
Dio buildDio(TokenStorage tokens) {
  final dio = Dio(BaseOptions(
    baseUrl: ApiConfig.baseUrl,
    connectTimeout: ApiConfig.connectTimeout,
    receiveTimeout: ApiConfig.receiveTimeout,
    contentType: 'application/json',
    responseType: ResponseType.json,
    headers: {'Accept': 'application/json'},
  ));

  dio.interceptors.add(InterceptorsWrapper(
    onRequest: (options, handler) async {
      final token = await tokens.read();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
      handler.next(options);
    },
    onError: (e, handler) {
      // On 401 we let the auth provider drop the token; we don't auto-retry
      // here because retry policy is up to the calling screen.
      handler.next(e);
    },
  ));

  return dio;
}
