import 'dart:convert';

import 'package:demiand_ai/core/services/secure_storage.dart';
import 'package:demiand_ai/features/profile/data/models/user_preferences_model.dart';

/// Local data source for profile operations
abstract class ProfileLocalDataSource {
  /// Gets cached user preferences
  Future<UserPreferencesModel?> getPreferences();

  /// Saves user preferences locally
  Future<void> savePreferences(UserPreferencesModel preferences);

  /// Clears cached preferences
  Future<void> clearPreferences();
}

/// Implementation of ProfileLocalDataSource
class ProfileLocalDataSourceImpl implements ProfileLocalDataSource {
  /// Creates a ProfileLocalDataSourceImpl
  ProfileLocalDataSourceImpl(this._secureStorage);

  final SecureStorage _secureStorage;

  static const String _preferencesKey = 'user_preferences';

  @override
  Future<UserPreferencesModel?> getPreferences() async {
    final json = await _secureStorage.read(_preferencesKey);
    if (json == null) return null;

    try {
      final data = jsonDecode(json) as Map<String, dynamic>;
      return UserPreferencesModel.fromJson(data);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> savePreferences(UserPreferencesModel preferences) async {
    final json = jsonEncode(preferences.toJson());
    await _secureStorage.write(_preferencesKey, json);
  }

  @override
  Future<void> clearPreferences() async {
    await _secureStorage.delete(_preferencesKey);
  }
}
