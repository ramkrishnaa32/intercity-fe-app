/// Integration test for [TripsService] against the live FastAPI backend.
/// Skipped if the backend is unreachable.
library;

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:intercity/config/api_config.dart';
import 'package:intercity/services/auth_service.dart';
import 'package:intercity/services/trips_service.dart';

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

Dio _newDio({String? token}) => Dio(BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      contentType: 'application/json',
      headers: {
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    ));

void main() {
  test('GET /trips/cities returns seeded list', () async {
    if (!await _backendReachable()) {
      markTestSkipped('Backend not reachable');
      return;
    }
    final trips = TripsService(_newDio());
    final cities = await trips.listCities();
    expect(cities, contains('Bhubaneswar'));
    expect(cities, contains('Berhampur'));
    expect(cities.length, greaterThanOrEqualTo(5));
  });

  test('create -> search -> getById round-trip', () async {
    if (!await _backendReachable()) {
      markTestSkipped('Backend not reachable');
      return;
    }

    // Authenticate as a unique user.
    final phone = '+91990${DateTime.now().millisecondsSinceEpoch % 10000000}';
    final auth = AuthService(_newDio());
    final login = await auth.requestOtp(phone);
    final token = await auth.verifyOtp(phone: phone, otp: login.devOtp!);

    final trips = TripsService(_newDio(token: token.accessToken));

    final departure = DateTime.now().toUtc().add(const Duration(days: 1));
    final created = await trips.create(TripCreateRequest(
      source: 'Bhubaneswar',
      destination: 'Berhampur',
      departureTime: departure,
      availableSeats: 3,
      pricePerSeat: 350,
      vehicleType: 'sedan',
      vehicleNumber: 'OD 02 XX 9999',
    ));

    expect(created.source, 'Bhubaneswar');
    expect(created.destination, 'Berhampur');
    expect(created.seatsRemaining, 3);
    expect(created.driver.phone, phone);

    final results = await trips.search(
      source: 'Bhubaneswar',
      destination: 'Berhampur',
      date: DateTime(departure.year, departure.month, departure.day),
    );
    expect(results.where((t) => t.id == created.id), isNotEmpty);

    final detail = await trips.getById(created.id);
    expect(detail.id, created.id);
    expect(detail.driver.phone, phone);
  });
}
