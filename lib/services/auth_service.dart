import 'package:dio/dio.dart';

import '../models/auth.dart';
import '../models/user.dart';
import '../utils/api_errors.dart';

class AuthService {
  final Dio _dio;

  AuthService(this._dio);

  Future<LoginResponse> requestOtp(String phone) async {
    try {
      final r = await _dio.post('/auth/login', data: {'phone': phone});
      return LoginResponse.fromJson(r.data as Map<String, dynamic>);
    } catch (e) {
      throw toApiException(e);
    }
  }

  Future<TokenResponse> verifyOtp({
    required String phone,
    required String otp,
  }) async {
    try {
      final r = await _dio.post('/auth/verify', data: {
        'phone': phone,
        'otp': otp,
      });
      return TokenResponse.fromJson(r.data as Map<String, dynamic>);
    } catch (e) {
      throw toApiException(e);
    }
  }

  Future<User> me() async {
    try {
      final r = await _dio.get('/users/me');
      return User.fromJson(r.data as Map<String, dynamic>);
    } catch (e) {
      throw toApiException(e);
    }
  }

  Future<User> updateMe({String? name, bool? isDriver}) async {
    try {
      final body = <String, dynamic>{};
      if (name != null) body['name'] = name;
      if (isDriver != null) body['is_driver'] = isDriver;
      final r = await _dio.put('/users/me', data: body);
      return User.fromJson(r.data as Map<String, dynamic>);
    } catch (e) {
      throw toApiException(e);
    }
  }
}
