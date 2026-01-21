import 'package:equatable/equatable.dart';

/// Represents the authenticated user
class AuthUser extends Equatable {
  /// Creates an AuthUser
  const AuthUser({
    required this.id,
    required this.email,
    required this.name,
    this.avatarUrl,
    this.phoneNumber,
    this.isEmailVerified = false,
    this.createdAt,
  });

  /// Unique user identifier
  final String id;

  /// User email address
  final String email;

  /// User's display name
  final String name;

  /// URL to user's avatar image
  final String? avatarUrl;

  /// User's phone number
  final String? phoneNumber;

  /// Whether the email has been verified
  final bool isEmailVerified;

  /// When the account was created
  final DateTime? createdAt;

  /// User's initials for avatar fallback
  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  /// Creates a copy with updated fields
  AuthUser copyWith({
    String? id,
    String? email,
    String? name,
    String? avatarUrl,
    String? phoneNumber,
    bool? isEmailVerified,
    DateTime? createdAt,
    bool clearAvatarUrl = false,
  }) {
    return AuthUser(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      avatarUrl: clearAvatarUrl ? null : (avatarUrl ?? this.avatarUrl),
      phoneNumber: phoneNumber ?? this.phoneNumber,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        email,
        name,
        avatarUrl,
        phoneNumber,
        isEmailVerified,
        createdAt,
      ];
}
