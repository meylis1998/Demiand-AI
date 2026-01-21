import 'package:demiand_ai/core/api/api_client.dart';
import 'package:demiand_ai/core/api/api_endpoints.dart';
import 'package:demiand_ai/features/auth/data/models/auth_user_model.dart';
import 'package:demiand_ai/features/profile/data/models/user_preferences_model.dart';
import 'package:demiand_ai/features/profile/data/models/user_stats_model.dart';
import 'package:dio/dio.dart';

/// Remote data source for profile operations
abstract class ProfileRemoteDataSource {
  /// Gets the current user profile
  Future<AuthUserModel> getProfile();

  /// Updates the user profile
  Future<AuthUserModel> updateProfile({
    String? name,
    String? phoneNumber,
    String? avatarUrl,
  });

  /// Uploads a new avatar
  Future<String> uploadAvatar(String imagePath);

  /// Deletes the user's avatar
  Future<void> deleteAvatar();

  /// Gets user preferences
  Future<UserPreferencesModel> getPreferences();

  /// Updates user preferences
  Future<UserPreferencesModel> updatePreferences(UserPreferencesModel prefs);

  /// Changes the user's password
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  /// Deletes the user account
  Future<void> deleteAccount();

  /// Requests account data export
  Future<void> requestDataExport();

  /// Gets user statistics
  Future<UserStatsModel> getUserStats();
}

/// Implementation of ProfileRemoteDataSource
class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  /// Creates a ProfileRemoteDataSourceImpl
  ProfileRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<AuthUserModel> getProfile() async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      ApiEndpoints.me,
    );
    return AuthUserModel.fromJson(response);
  }

  @override
  Future<AuthUserModel> updateProfile({
    String? name,
    String? phoneNumber,
    String? avatarUrl,
  }) async {
    final data = <String, dynamic>{};
    if (name != null) data['name'] = name;
    if (phoneNumber != null) data['phone_number'] = phoneNumber;
    if (avatarUrl != null) data['avatar_url'] = avatarUrl;

    final response = await _apiClient.patch<Map<String, dynamic>>(
      ApiEndpoints.updateProfile,
      data: data,
    );
    return AuthUserModel.fromJson(response);
  }

  @override
  Future<String> uploadAvatar(String imagePath) async {
    final formData = FormData.fromMap({
      'avatar': await MultipartFile.fromFile(imagePath),
    });

    final response = await _apiClient.post<Map<String, dynamic>>(
      '${ApiEndpoints.updateProfile}/avatar',
      data: formData,
    );

    return response['avatar_url'] as String;
  }

  @override
  Future<void> deleteAvatar() async {
    await _apiClient.delete<void>('${ApiEndpoints.updateProfile}/avatar');
  }

  @override
  Future<UserPreferencesModel> getPreferences() async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      '${ApiEndpoints.me}/preferences',
    );
    return UserPreferencesModel.fromJson(response);
  }

  @override
  Future<UserPreferencesModel> updatePreferences(
    UserPreferencesModel prefs,
  ) async {
    final response = await _apiClient.patch<Map<String, dynamic>>(
      '${ApiEndpoints.me}/preferences',
      data: prefs.toJson(),
    );
    return UserPreferencesModel.fromJson(response);
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _apiClient.post<void>(
      ApiEndpoints.changePassword,
      data: {
        'current_password': currentPassword,
        'new_password': newPassword,
      },
    );
  }

  @override
  Future<void> deleteAccount() async {
    await _apiClient.delete<void>(ApiEndpoints.deleteAccount);
  }

  @override
  Future<void> requestDataExport() async {
    await _apiClient.post<void>('${ApiEndpoints.me}/export');
  }

  @override
  Future<UserStatsModel> getUserStats() async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      '${ApiEndpoints.me}/stats',
    );
    return UserStatsModel.fromJson(response);
  }
}
