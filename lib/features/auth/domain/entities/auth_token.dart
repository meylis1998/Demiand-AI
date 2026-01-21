import 'package:equatable/equatable.dart';

/// Represents authentication tokens
class AuthToken extends Equatable {
  /// Creates an AuthToken
  const AuthToken({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
    this.tokenType = 'Bearer',
  });

  /// The access token for API authentication
  final String accessToken;

  /// The refresh token for obtaining new access tokens
  final String refreshToken;

  /// When the access token expires
  final DateTime expiresAt;

  /// Token type (usually 'Bearer')
  final String tokenType;

  /// Whether the access token has expired
  bool get isExpired => DateTime.now().isAfter(expiresAt);

  /// Whether the access token will expire soon (within 5 minutes)
  bool get isExpiringSoon {
    final fiveMinutesFromNow = DateTime.now().add(const Duration(minutes: 5));
    return fiveMinutesFromNow.isAfter(expiresAt);
  }

  /// Authorization header value
  String get authorizationHeader => '$tokenType $accessToken';

  @override
  List<Object?> get props => [accessToken, refreshToken, expiresAt, tokenType];
}

/// User credentials for authentication
class AuthCredentials extends Equatable {
  /// Creates AuthCredentials
  const AuthCredentials({
    required this.email,
    required this.password,
  });

  /// User email
  final String email;

  /// User password
  final String password;

  @override
  List<Object?> get props => [email, password];
}

/// Registration data for new users
class RegistrationData extends Equatable {
  /// Creates RegistrationData
  const RegistrationData({
    required this.email,
    required this.password,
    required this.name,
    this.phoneNumber,
  });

  /// User email
  final String email;

  /// User password
  final String password;

  /// User's full name
  final String name;

  /// Optional phone number
  final String? phoneNumber;

  @override
  List<Object?> get props => [email, password, name, phoneNumber];
}

/// Password reset request data
class PasswordResetData extends Equatable {
  /// Creates PasswordResetData
  const PasswordResetData({
    required this.email,
  });

  /// User email to send reset link
  final String email;

  @override
  List<Object?> get props => [email];
}

/// Password update data
class PasswordUpdateData extends Equatable {
  /// Creates PasswordUpdateData
  const PasswordUpdateData({
    required this.token,
    required this.newPassword,
  });

  /// Reset token from email
  final String token;

  /// New password
  final String newPassword;

  @override
  List<Object?> get props => [token, newPassword];
}
