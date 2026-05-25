class TripDriver {
  final String id;
  final String? name;
  final String phone;
  final double rating;

  const TripDriver({
    required this.id,
    required this.phone,
    required this.rating,
    this.name,
  });

  factory TripDriver.fromJson(Map<String, dynamic> json) => TripDriver(
        id: json['id'] as String,
        name: json['name'] as String?,
        phone: json['phone'] as String,
        rating: (json['rating'] as num).toDouble(),
      );
}

class Trip {
  final String id;
  final TripDriver driver;
  final String source;
  final String destination;
  final double sourceLat;
  final double sourceLng;
  final double destinationLat;
  final double destinationLng;
  final DateTime departureTime;
  final int availableSeats;
  final int seatsBooked;
  final double pricePerSeat;
  final String? vehicleType;
  final String? vehicleNumber;
  final String status;
  final DateTime createdAt;

  const Trip({
    required this.id,
    required this.driver,
    required this.source,
    required this.destination,
    required this.sourceLat,
    required this.sourceLng,
    required this.destinationLat,
    required this.destinationLng,
    required this.departureTime,
    required this.availableSeats,
    required this.seatsBooked,
    required this.pricePerSeat,
    required this.status,
    required this.createdAt,
    this.vehicleType,
    this.vehicleNumber,
  });

  int get seatsRemaining => availableSeats - seatsBooked;

  factory Trip.fromJson(Map<String, dynamic> json) => Trip(
        id: json['id'] as String,
        driver: TripDriver.fromJson(json['driver'] as Map<String, dynamic>),
        source: json['source'] as String,
        destination: json['destination'] as String,
        sourceLat: (json['source_lat'] as num).toDouble(),
        sourceLng: (json['source_lng'] as num).toDouble(),
        destinationLat: (json['destination_lat'] as num).toDouble(),
        destinationLng: (json['destination_lng'] as num).toDouble(),
        departureTime: DateTime.parse(json['departure_time'] as String),
        availableSeats: json['available_seats'] as int,
        seatsBooked: json['seats_booked'] as int,
        pricePerSeat: double.parse(json['price_per_seat'].toString()),
        vehicleType: json['vehicle_type'] as String?,
        vehicleNumber: json['vehicle_number'] as String?,
        status: json['status'] as String,
        createdAt: DateTime.parse(json['created_at'] as String),
      );
}
