import 'package:demiand_ai/features/profile/domain/repositories/profile_repository.dart';

/// Data model for user statistics
class UserStatsModel extends UserStats {
  /// Creates a UserStatsModel
  const UserStatsModel({
    required super.recipesCooked,
    required super.favoriteRecipes,
    required super.postsCreated,
    required super.devicesPaired,
    required super.aiConversations,
    required super.memberSince,
    super.cookingStreak,
    super.totalCookingTime,
  });

  /// Creates a UserStatsModel from JSON
  factory UserStatsModel.fromJson(Map<String, dynamic> json) {
    return UserStatsModel(
      recipesCooked: json['recipes_cooked'] as int? ?? 0,
      favoriteRecipes: json['favorite_recipes'] as int? ?? 0,
      postsCreated: json['posts_created'] as int? ?? 0,
      devicesPaired: json['devices_paired'] as int? ?? 0,
      aiConversations: json['ai_conversations'] as int? ?? 0,
      memberSince: DateTime.tryParse(json['member_since'] as String? ?? '') ??
          DateTime.now(),
      cookingStreak: json['cooking_streak'] as int? ?? 0,
      totalCookingTime: Duration(
        minutes: json['total_cooking_time_minutes'] as int? ?? 0,
      ),
    );
  }

  /// Converts to JSON
  Map<String, dynamic> toJson() {
    return {
      'recipes_cooked': recipesCooked,
      'favorite_recipes': favoriteRecipes,
      'posts_created': postsCreated,
      'devices_paired': devicesPaired,
      'ai_conversations': aiConversations,
      'member_since': memberSince.toIso8601String(),
      'cooking_streak': cookingStreak,
      'total_cooking_time_minutes': totalCookingTime.inMinutes,
    };
  }
}
