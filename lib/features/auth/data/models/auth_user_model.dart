import 'package:demiand_ai/features/auth/domain/entities/auth_user.dart';

/// Data model for AuthUser with JSON serialization
class AuthUserModel extends AuthUser {
  /// Creates an AuthUserModel
  const AuthUserModel({
    required super.id,
    required super.email,
    required super.name,
    super.avatarUrl,
    super.phoneNumber,
    super.isEmailVerified,
    super.createdAt,
  });

  /// Creates an AuthUserModel from JSON
  factory AuthUserModel.fromJson(Map<String, dynamic> json) {
    return AuthUserModel(
      id: json['id'] as String,
      email: json['email'] as String,
      name: json['name'] as String,
      avatarUrl: json['avatar_url'] as String?,
      phoneNumber: json['phone_number'] as String?,
      isEmailVerified: json['is_email_verified'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
    );
  }

  /// Creates an AuthUserModel from domain entity
  factory AuthUserModel.fromEntity(AuthUser entity) {
    return AuthUserModel(
      id: entity.id,
      email: entity.email,
      name: entity.name,
      avatarUrl: entity.avatarUrl,
      phoneNumber: entity.phoneNumber,
      isEmailVerified: entity.isEmailVerified,
      createdAt: entity.createdAt,
    );
  }

  /// Converts to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'avatar_url': avatarUrl,
      'phone_number': phoneNumber,
      'is_email_verified': isEmailVerified,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}
