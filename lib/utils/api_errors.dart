import 'package:dio/dio.dart';

/// Domain-level exception we surface to UI from any API call.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// Normalise Dio errors and FastAPI's `{"detail": "..."}` envelope into a
/// single [ApiException] that screens can display directly.
ApiException toApiException(Object error) {
  if (error is DioException) {
    final resp = error.response;
    final status = resp?.statusCode;
    final data = resp?.data;
    if (data is Map && data['detail'] != null) {
      return ApiException(data['detail'].toString(), statusCode: status);
    }
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return ApiException('Network timeout. Is the backend running?',
          statusCode: status);
    }
    if (error.type == DioExceptionType.connectionError) {
      return ApiException('Cannot reach the backend at ${error.requestOptions.baseUrl}.',
          statusCode: status);
    }
    return ApiException(error.message ?? 'Network error', statusCode: status);
  }
  return ApiException(error.toString());
}
