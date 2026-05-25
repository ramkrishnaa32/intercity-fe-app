import 'package:dio/dio.dart';

import '../models/trip.dart';
import '../utils/api_errors.dart';

class TripCreateRequest {
  final String source;
  final String destination;
  final DateTime departureTime;
  final int availableSeats;
  final double pricePerSeat;
  final String? vehicleType;
  final String? vehicleNumber;

  const TripCreateRequest({
    required this.source,
    required this.destination,
    required this.departureTime,
    required this.availableSeats,
    required this.pricePerSeat,
    this.vehicleType,
    this.vehicleNumber,
  });

  Map<String, dynamic> toJson() => {
        'source': source,
        'destination': destination,
        'departure_time': departureTime.toUtc().toIso8601String(),
        'available_seats': availableSeats,
        'price_per_seat': pricePerSeat.toStringAsFixed(2),
        if (vehicleType != null) 'vehicle_type': vehicleType,
        if (vehicleNumber != null) 'vehicle_number': vehicleNumber,
      };
}

class TripsService {
  final Dio _dio;
  TripsService(this._dio);

  Future<List<String>> listCities() async {
    try {
      final r = await _dio.get('/trips/cities');
      return ((r.data as Map<String, dynamic>)['cities'] as List)
          .cast<String>();
    } catch (e) {
      throw toApiException(e);
    }
  }

  Future<List<Trip>> search({
    String? source,
    String? destination,
    DateTime? date,
  }) async {
    try {
      final params = <String, dynamic>{};
      if (source != null && source.isNotEmpty) params['source'] = source;
      if (destination != null && destination.isNotEmpty) {
        params['destination'] = destination;
      }
      if (date != null) {
        params['date'] =
            '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      }
      final r = await _dio.get('/trips/search', queryParameters: params);
      final results = (r.data as Map<String, dynamic>)['results'] as List;
      return results
          .map((j) => Trip.fromJson(j as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw toApiException(e);
    }
  }

  Future<Trip> getById(String id) async {
    try {
      final r = await _dio.get('/trips/$id');
      return Trip.fromJson(r.data as Map<String, dynamic>);
    } catch (e) {
      throw toApiException(e);
    }
  }

  Future<Trip> create(TripCreateRequest req) async {
    try {
      final r = await _dio.post('/trips', data: req.toJson());
      return Trip.fromJson(r.data as Map<String, dynamic>);
    } catch (e) {
      throw toApiException(e);
    }
  }
}
