import 'dart:convert';

import 'package:demiand_ai/core/services/secure_storage.dart';
import 'package:demiand_ai/features/auth/data/models/auth_token_model.dart';
import 'package:demiand_ai/features/auth/data/models/auth_user_model.dart';

/// Local data source for authentication
abstract class AuthLocalDataSource {
  /// Saves authentication tokens
  Future<void> saveTokens(AuthTokenModel tokens);

  /// Gets stored tokens
  Future<AuthTokenModel?> getTokens();

  /// Saves the current user
  Future<void> saveUser(AuthUserModel user);

  /// Gets the cached user
  Future<AuthUserModel?> getUser();

  /// Clears all auth data
  Future<void> clearAuthData();

  /// Checks if user is logged in
  Future<bool> isLoggedIn();
}

/// Implementation of AuthLocalDataSource
class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  /// Creates an AuthLocalDataSourceImpl
  AuthLocalDataSourceImpl(this._secureStorage);

  final SecureStorage _secureStorage;

  static const String _userKey = 'cached_user';

  @override
  Future<void> saveTokens(AuthTokenModel tokens) async {
    await _secureStorage.saveTokens(
      accessToken: tokens.accessToken,
      refreshToken: tokens.refreshToken,
      expiresAt: tokens.expiresAt,
    );
  }

  @override
  Future<AuthTokenModel?> getTokens() async {
    final accessToken = await _secureStorage.getAccessToken();
    final refreshToken = await _secureStorage.getRefreshToken();
    final expiresAt = await _secureStorage.getTokenExpiry();

    if (accessToken == null || refreshToken == null) {
      return null;
    }

    return AuthTokenModel(
      accessToken: accessToken,
      refreshToken: refreshToken,
      expiresAt: expiresAt ?? DateTime.now(),
    );
  }

  @override
  Future<void> saveUser(AuthUserModel user) async {
    await _secureStorage.write(_userKey, jsonEncode(user.toJson()));
  }

  @override
  Future<AuthUserModel?> getUser() async {
    final userJson = await _secureStorage.read(_userKey);
    if (userJson == null) {
      return null;
    }

    try {
      final json = jsonDecode(userJson) as Map<String, dynamic>;
      return AuthUserModel.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> clearAuthData() async {
    await _secureStorage.clearAuth();
    await _secureStorage.delete(_userKey);
  }

  @override
  Future<bool> isLoggedIn() async {
    final token = await _secureStorage.getAccessToken();
    return token != null;
  }
}
