class User {
  final String id;
  final String? name;
  final String phone;
  final double rating;
  final bool verified;
  final bool isDriver;
  final DateTime createdAt;

  const User({
    required this.id,
    required this.phone,
    required this.rating,
    required this.verified,
    required this.isDriver,
    required this.createdAt,
    this.name,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      name: json['name'] as String?,
      phone: json['phone'] as String,
      rating: (json['rating'] as num).toDouble(),
      verified: json['verified'] as bool,
      isDriver: json['is_driver'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  User copyWith({String? name, bool? isDriver}) => User(
        id: id,
        name: name ?? this.name,
        phone: phone,
        rating: rating,
        verified: verified,
        isDriver: isDriver ?? this.isDriver,
        createdAt: createdAt,
      );
}
