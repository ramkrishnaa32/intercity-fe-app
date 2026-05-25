import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Thin wrapper around `flutter_secure_storage` so the rest of the app
/// doesn't see the underlying plugin.
class TokenStorage {
  static const _kAccessToken = 'access_token';

  final FlutterSecureStorage _storage;

  TokenStorage([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  Future<String?> read() => _storage.read(key: _kAccessToken);
  Future<void> write(String token) =>
      _storage.write(key: _kAccessToken, value: token);
  Future<void> clear() => _storage.delete(key: _kAccessToken);
}
