import 'package:equatable/equatable.dart';

/// User entity representing an authenticated user
class User extends Equatable {
  /// Creates a User
  const User({
    required this.id,
    required this.email,
    this.name,
    this.avatarUrl,
    this.phone,
    this.bio,
    this.createdAt,
    this.updatedAt,
  });

  /// Unique identifier
  final String id;

  /// Email address
  final String email;

  /// Display name
  final String? name;

  /// Avatar image URL
  final String? avatarUrl;

  /// Phone number
  final String? phone;

  /// User biography
  final String? bio;

  /// Account creation date
  final DateTime? createdAt;

  /// Last update date
  final DateTime? updatedAt;

  /// Empty user for unauthenticated state
  static const empty = User(id: '', email: '');

  /// Whether this user is empty/unauthenticated
  bool get isEmpty => this == empty;

  /// Whether this user is not empty/authenticated
  bool get isNotEmpty => !isEmpty;

  /// Display name or email prefix
  String get displayName {
    if (name != null && name!.isNotEmpty) {
      return name!;
    }
    return email.split('@').first;
  }

  /// User initials for avatar placeholder
  String get initials {
    final nameParts = displayName.split(' ');
    if (nameParts.length >= 2) {
      return '${nameParts.first[0]}${nameParts.last[0]}'.toUpperCase();
    }
    return displayName.substring(0, displayName.length.clamp(0, 2)).toUpperCase();
  }

  /// Creates a copy with updated fields
  User copyWith({
    String? id,
    String? email,
    String? name,
    String? avatarUrl,
    String? phone,
    String? bio,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      phone: phone ?? this.phone,
      bio: bio ?? this.bio,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        email,
        name,
        avatarUrl,
        phone,
        bio,
        createdAt,
        updatedAt,
      ];
}
