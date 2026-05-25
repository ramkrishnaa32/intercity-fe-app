import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../services/token_storage.dart';
import '../services/trips_service.dart';

final tokenStorageProvider = Provider<TokenStorage>((ref) => TokenStorage());

final dioProvider = Provider<Dio>((ref) {
  final tokens = ref.watch(tokenStorageProvider);
  return buildDio(tokens);
});

final authServiceProvider =
    Provider<AuthService>((ref) => AuthService(ref.watch(dioProvider)));

final tripsServiceProvider =
    Provider<TripsService>((ref) => TripsService(ref.watch(dioProvider)));

/// Cities supported by the backend for source/destination pickers.
/// Cached for the session; refresh with `ref.invalidate(citiesProvider)`.
final citiesProvider = FutureProvider<List<String>>(
  (ref) => ref.watch(tripsServiceProvider).listCities(),
);
