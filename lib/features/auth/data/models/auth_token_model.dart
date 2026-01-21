import 'package:demiand_ai/features/auth/domain/entities/auth_token.dart';

/// Data model for AuthToken with JSON serialization
class AuthTokenModel extends AuthToken {
  /// Creates an AuthTokenModel
  const AuthTokenModel({
    required super.accessToken,
    required super.refreshToken,
    required super.expiresAt,
    super.tokenType,
  });

  /// Creates an AuthTokenModel from JSON
  factory AuthTokenModel.fromJson(Map<String, dynamic> json) {
    return AuthTokenModel(
      accessToken: json['access_token'] as String,
      refreshToken: json['refresh_token'] as String,
      expiresAt: DateTime.parse(json['expires_at'] as String),
      tokenType: json['token_type'] as String? ?? 'Bearer',
    );
  }

  /// Creates an AuthTokenModel from domain entity
  factory AuthTokenModel.fromEntity(AuthToken entity) {
    return AuthTokenModel(
      accessToken: entity.accessToken,
      refreshToken: entity.refreshToken,
      expiresAt: entity.expiresAt,
      tokenType: entity.tokenType,
    );
  }

  /// Converts to JSON
  Map<String, dynamic> toJson() {
    return {
      'access_token': accessToken,
      'refresh_token': refreshToken,
      'expires_at': expiresAt.toIso8601String(),
      'token_type': tokenType,
    };
  }
}
