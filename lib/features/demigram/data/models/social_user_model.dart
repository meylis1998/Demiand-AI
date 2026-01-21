import 'package:demiand_ai/features/demigram/domain/entities/social_user.dart';

/// Data model for SocialUser
class SocialUserModel extends SocialUser {
  /// Creates a SocialUserModel
  const SocialUserModel({
    required super.id,
    required super.username,
    required super.displayName,
    super.avatarUrl,
    super.bio,
    super.postsCount = 0,
    super.followersCount = 0,
    super.followingCount = 0,
    super.isFollowing = false,
    super.isFollowedBy = false,
    super.recipesCount = 0,
    super.badges = const [],
  });

  /// Creates a SocialUserModel from JSON
  factory SocialUserModel.fromJson(Map<String, dynamic> json) {
    return SocialUserModel(
      id: json['id'] as String,
      username: json['username'] as String,
      displayName: json['display_name'] as String,
      avatarUrl: json['avatar_url'] as String?,
      bio: json['bio'] as String?,
      postsCount: (json['posts_count'] as num?)?.toInt() ?? 0,
      followersCount: (json['followers_count'] as num?)?.toInt() ?? 0,
      followingCount: (json['following_count'] as num?)?.toInt() ?? 0,
      isFollowing: (json['is_following'] as bool?) ?? false,
      isFollowedBy: (json['is_followed_by'] as bool?) ?? false,
      recipesCount: (json['recipes_count'] as num?)?.toInt() ?? 0,
      badges: (json['badges'] as List<dynamic>?)
              ?.map((e) => BadgeModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }

  /// Creates a SocialUserModel from domain entity
  factory SocialUserModel.fromEntity(SocialUser user) {
    return SocialUserModel(
      id: user.id,
      username: user.username,
      displayName: user.displayName,
      avatarUrl: user.avatarUrl,
      bio: user.bio,
      postsCount: user.postsCount,
      followersCount: user.followersCount,
      followingCount: user.followingCount,
      isFollowing: user.isFollowing,
      isFollowedBy: user.isFollowedBy,
      recipesCount: user.recipesCount,
      badges: user.badges,
    );
  }

  /// Converts to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'display_name': displayName,
      'avatar_url': avatarUrl,
      'bio': bio,
      'posts_count': postsCount,
      'followers_count': followersCount,
      'following_count': followingCount,
      'is_following': isFollowing,
      'is_followed_by': isFollowedBy,
      'recipes_count': recipesCount,
      'badges': badges.map((e) => BadgeModel.fromEntity(e).toJson()).toList(),
    };
  }
}

/// Data model for Badge
class BadgeModel extends Badge {
  /// Creates a BadgeModel
  const BadgeModel({
    required super.id,
    required super.name,
    required super.iconUrl,
    super.description,
    super.earnedAt,
  });

  /// Creates a BadgeModel from JSON
  factory BadgeModel.fromJson(Map<String, dynamic> json) {
    return BadgeModel(
      id: json['id'] as String,
      name: json['name'] as String,
      iconUrl: json['icon_url'] as String,
      description: json['description'] as String?,
      earnedAt: json['earned_at'] != null
          ? DateTime.parse(json['earned_at'] as String)
          : null,
    );
  }

  /// Creates a BadgeModel from domain entity
  factory BadgeModel.fromEntity(Badge badge) {
    return BadgeModel(
      id: badge.id,
      name: badge.name,
      iconUrl: badge.iconUrl,
      description: badge.description,
      earnedAt: badge.earnedAt,
    );
  }

  /// Converts to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'icon_url': iconUrl,
      'description': description,
      'earned_at': earnedAt?.toIso8601String(),
    };
  }
}
