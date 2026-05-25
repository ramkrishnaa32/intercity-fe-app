/// Integration test for [AuthService] against the real FastAPI backend.
///
/// Skipped unless the backend is reachable at [ApiConfig.baseUrl]. Run with:
///     flutter test test/auth_service_integration_test.dart
///
/// This proves the FE/BE JSON contract: anything broken here means the
/// shapes are out of sync.
library;

import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:intercity/config/api_config.dart';
import 'package:intercity/services/auth_service.dart';
import 'package:intercity/utils/api_errors.dart';

Future<bool> _backendReachable() async {
  try {
    final r = await Dio(BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: const Duration(seconds: 2),
      receiveTimeout: const Duration(seconds: 2),
    )).get('/health');
    return r.statusCode == 200;
  } catch (_) {
    return false;
  }
}

void main() {
  late AuthService auth;

  setUpAll(() async {
    final ok = await _backendReachable();
    if (!ok) {
      stdout.writeln('Backend not reachable at ${ApiConfig.baseUrl}; skipping.');
      return;
    }
    final dio = Dio(BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      headers: {'Accept': 'application/json'},
      contentType: 'application/json',
    ));
    auth = AuthService(dio);
  });

  test('login -> verify -> me round-trip parses correctly', () async {
    if (!await _backendReachable()) {
      markTestSkipped('Backend not reachable');
      return;
    }

    // Use a fresh phone so we don't collide with the curl test above.
    final phone = '+91987650${DateTime.now().millisecondsSinceEpoch % 10000}';

    final login = await auth.requestOtp(phone);
    expect(login.otpSent, isTrue);
    expect(login.devOtp, '123456');
    expect(login.expiresInSeconds, greaterThan(0));

    final token = await auth.verifyOtp(phone: phone, otp: login.devOtp!);
    expect(token.accessToken, isNotEmpty);
    expect(token.tokenType, 'bearer');
    expect(token.user.phone, phone);
    expect(token.user.verified, isTrue);
    expect(token.user.isDriver, isFalse);

    // Attach the token manually for the /me call since this test bypasses
    // the interceptor (no TokenStorage).
    final authed = AuthService(Dio(BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer ${token.accessToken}',
      },
      contentType: 'application/json',
    )));

    final me = await authed.me();
    expect(me.id, token.user.id);
    expect(me.phone, phone);

    final updated = await authed.updateMe(name: 'Test User', isDriver: true);
    expect(updated.name, 'Test User');
    expect(updated.isDriver, isTrue);
  });

  test('verify with wrong OTP surfaces a clean ApiException', () async {
    if (!await _backendReachable()) {
      markTestSkipped('Backend not reachable');
      return;
    }
    final phone = '+91987651${DateTime.now().millisecondsSinceEpoch % 10000}';
    await auth.requestOtp(phone);

    expect(
      () => auth.verifyOtp(phone: phone, otp: '000000'),
      throwsA(
        isA<ApiException>()
            .having((e) => e.statusCode, 'statusCode', 401)
            .having((e) => e.message, 'message', 'otp_mismatch'),
      ),
    );
  });
}
