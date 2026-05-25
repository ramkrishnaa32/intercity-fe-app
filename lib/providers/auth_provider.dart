import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user.dart';
import 'api_providers.dart';

/// What screens see for auth.
sealed class AuthState {
  const AuthState();
}

/// Initial state while we read the token from secure storage.
class AuthLoading extends AuthState {
  const AuthLoading();
}

/// No token (or token is invalid).
class AuthSignedOut extends AuthState {
  const AuthSignedOut();
}

/// Logged-in user with current profile.
class AuthSignedIn extends AuthState {
  final User user;
  const AuthSignedIn(this.user);
}

class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    // Kick off restore on first build. We don't await here so the UI can
    // render a splash while we figure it out.
    Future.microtask(_restore);
    return const AuthLoading();
  }

  Future<void> _restore() async {
    final tokens = ref.read(tokenStorageProvider);
    final token = await tokens.read();
    if (token == null || token.isEmpty) {
      state = const AuthSignedOut();
      return;
    }
    try {
      final user = await ref.read(authServiceProvider).me();
      state = AuthSignedIn(user);
    } catch (_) {
      await tokens.clear();
      state = const AuthSignedOut();
    }
  }

  /// Step 1 of login: request OTP. Returns the dev OTP (in dev mode only)
  /// so the UI can prefill the OTP field for fast manual testing.
  Future<String?> requestOtp(String phone) async {
    final r = await ref.read(authServiceProvider).requestOtp(phone);
    return r.devOtp;
  }

  /// Step 2 of login: verify OTP, persist token, fetch profile.
  Future<void> verifyOtp({required String phone, required String otp}) async {
    final r = await ref
        .read(authServiceProvider)
        .verifyOtp(phone: phone, otp: otp);
    await ref.read(tokenStorageProvider).write(r.accessToken);
    state = AuthSignedIn(r.user);
  }

  Future<void> refreshMe() async {
    try {
      final user = await ref.read(authServiceProvider).me();
      state = AuthSignedIn(user);
    } catch (_) {
      await signOut();
    }
  }

  Future<void> updateProfile({String? name, bool? isDriver}) async {
    final updated = await ref
        .read(authServiceProvider)
        .updateMe(name: name, isDriver: isDriver);
    state = AuthSignedIn(updated);
  }

  Future<void> signOut() async {
    await ref.read(tokenStorageProvider).clear();
    state = const AuthSignedOut();
  }
}

final authControllerProvider =
    NotifierProvider<AuthController, AuthState>(AuthController.new);
