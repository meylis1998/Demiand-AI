import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/auth/domain/entities/auth_user.dart';
import 'package:demiand_ai/features/profile/domain/entities/user_preferences.dart';
import 'package:fpdart/fpdart.dart';

/// Repository interface for profile operations
abstract class ProfileRepository {
  /// Gets the current user profile
  Future<Either<Failure, AuthUser>> getProfile();

  /// Updates the user profile
  Future<Either<Failure, AuthUser>> updateProfile({
    String? name,
    String? phoneNumber,
    String? avatarUrl,
  });

  /// Updates the user's avatar
  Future<Either<Failure, String>> updateAvatar(String imagePath);

  /// Deletes the user's avatar
  Future<Either<Failure, void>> deleteAvatar();

  /// Gets user preferences
  Future<Either<Failure, UserPreferences>> getPreferences();

  /// Updates user preferences
  Future<Either<Failure, UserPreferences>> updatePreferences(
    UserPreferences preferences,
  );

  /// Changes the user's password
  Future<Either<Failure, void>> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  /// Deletes the user account
  Future<Either<Failure, void>> deleteAccount();

  /// Requests account data export
  Future<Either<Failure, void>> requestDataExport();

  /// Gets the user's activity statistics
  Future<Either<Failure, UserStats>> getUserStats();
}

/// User activity statistics
class UserStats {
  /// Creates UserStats
  const UserStats({
    required this.recipesCooked,
    required this.favoriteRecipes,
    required this.postsCreated,
    required this.devicesPaired,
    required this.aiConversations,
    required this.memberSince,
    this.cookingStreak = 0,
    this.totalCookingTime = Duration.zero,
  });

  /// Number of recipes cooked
  final int recipesCooked;

  /// Number of favorite recipes
  final int favoriteRecipes;

  /// Number of social posts created
  final int postsCreated;

  /// Number of devices paired
  final int devicesPaired;

  /// Number of AI conversations
  final int aiConversations;

  /// Date when user joined
  final DateTime memberSince;

  /// Current cooking streak in days
  final int cookingStreak;

  /// Total time spent cooking
  final Duration totalCookingTime;
}
