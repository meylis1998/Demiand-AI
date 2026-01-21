import 'package:equatable/equatable.dart';

/// Represents a user profile in Demigram social context
class SocialUser extends Equatable {
  /// Creates a SocialUser
  const SocialUser({
    required this.id,
    required this.username,
    required this.displayName,
    this.avatarUrl,
    this.bio,
    this.postsCount = 0,
    this.followersCount = 0,
    this.followingCount = 0,
    this.isFollowing = false,
    this.isFollowedBy = false,
    this.recipesCount = 0,
    this.badges = const [],
  });

  /// Unique user identifier
  final String id;

  /// Username (handle)
  final String username;

  /// Display name
  final String displayName;

  /// Avatar URL
  final String? avatarUrl;

  /// User bio/description
  final String? bio;

  /// Number of posts
  final int postsCount;

  /// Number of followers
  final int followersCount;

  /// Number of users being followed
  final int followingCount;

  /// Whether current user is following this user
  final bool isFollowing;

  /// Whether this user follows current user
  final bool isFollowedBy;

  /// Number of recipes shared
  final int recipesCount;

  /// Achievement badges
  final List<Badge> badges;

  /// Whether users follow each other
  bool get isMutualFollow => isFollowing && isFollowedBy;

  /// Creates a copy with updated fields
  SocialUser copyWith({
    String? id,
    String? username,
    String? displayName,
    String? avatarUrl,
    String? bio,
    int? postsCount,
    int? followersCount,
    int? followingCount,
    bool? isFollowing,
    bool? isFollowedBy,
    int? recipesCount,
    List<Badge>? badges,
  }) {
    return SocialUser(
      id: id ?? this.id,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      bio: bio ?? this.bio,
      postsCount: postsCount ?? this.postsCount,
      followersCount: followersCount ?? this.followersCount,
      followingCount: followingCount ?? this.followingCount,
      isFollowing: isFollowing ?? this.isFollowing,
      isFollowedBy: isFollowedBy ?? this.isFollowedBy,
      recipesCount: recipesCount ?? this.recipesCount,
      badges: badges ?? this.badges,
    );
  }

  @override
  List<Object?> get props => [
        id,
        username,
        displayName,
        avatarUrl,
        bio,
        postsCount,
        followersCount,
        followingCount,
        isFollowing,
        isFollowedBy,
        recipesCount,
        badges,
      ];
}

/// Achievement badge
class Badge extends Equatable {
  /// Creates a Badge
  const Badge({
    required this.id,
    required this.name,
    required this.iconUrl,
    this.description,
    this.earnedAt,
  });

  /// Unique badge identifier
  final String id;

  /// Badge name
  final String name;

  /// Badge icon URL
  final String iconUrl;

  /// Badge description
  final String? description;

  /// When the badge was earned
  final DateTime? earnedAt;

  @override
  List<Object?> get props => [id, name, iconUrl, description, earnedAt];
}
