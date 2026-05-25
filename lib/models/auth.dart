import 'user.dart';

class LoginResponse {
  final bool otpSent;
  final String? devOtp;
  final int expiresInSeconds;

  const LoginResponse({
    required this.otpSent,
    required this.expiresInSeconds,
    this.devOtp,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) => LoginResponse(
        otpSent: json['otp_sent'] as bool,
        devOtp: json['dev_otp'] as String?,
        expiresInSeconds: json['expires_in_seconds'] as int,
      );
}

class TokenResponse {
  final String accessToken;
  final String tokenType;
  final int expiresInMinutes;
  final User user;

  const TokenResponse({
    required this.accessToken,
    required this.tokenType,
    required this.expiresInMinutes,
    required this.user,
  });

  factory TokenResponse.fromJson(Map<String, dynamic> json) => TokenResponse(
        accessToken: json['access_token'] as String,
        tokenType: json['token_type'] as String? ?? 'bearer',
        expiresInMinutes: json['expires_in_minutes'] as int,
        user: User.fromJson(json['user'] as Map<String, dynamic>),
      );
}
