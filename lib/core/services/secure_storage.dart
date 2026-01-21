import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Service for secure storage operations
class SecureStorage {
  /// Creates a SecureStorage
  SecureStorage() : _storage = const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  // Key constants
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _tokenExpiryKey = 'token_expiry';
  static const String _userIdKey = 'user_id';

  /// Saves authentication tokens
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
    DateTime? expiresAt,
  }) async {
    await Future.wait([
      _storage.write(key: _accessTokenKey, value: accessToken),
      _storage.write(key: _refreshTokenKey, value: refreshToken),
      if (expiresAt != null)
        _storage.write(
          key: _tokenExpiryKey,
          value: expiresAt.toIso8601String(),
        ),
    ]);
  }

  /// Gets the access token
  Future<String?> getAccessToken() async {
    return _storage.read(key: _accessTokenKey);
  }

  /// Gets the refresh token
  Future<String?> getRefreshToken() async {
    return _storage.read(key: _refreshTokenKey);
  }

  /// Gets the token expiry time
  Future<DateTime?> getTokenExpiry() async {
    final expiry = await _storage.read(key: _tokenExpiryKey);
    return expiry != null ? DateTime.tryParse(expiry) : null;
  }

  /// Checks if the access token has expired
  Future<bool> isTokenExpired() async {
    final expiry = await getTokenExpiry();
    if (expiry == null) return true;
    return DateTime.now().isAfter(expiry);
  }

  /// Saves the user ID
  Future<void> saveUserId(String userId) async {
    await _storage.write(key: _userIdKey, value: userId);
  }

  /// Gets the user ID
  Future<String?> getUserId() async {
    return _storage.read(key: _userIdKey);
  }

  /// Clears all authentication data
  Future<void> clearAuth() async {
    await Future.wait([
      _storage.delete(key: _accessTokenKey),
      _storage.delete(key: _refreshTokenKey),
      _storage.delete(key: _tokenExpiryKey),
      _storage.delete(key: _userIdKey),
    ]);
  }

  /// Clears all secure storage data
  Future<void> clearAll() async {
    await _storage.deleteAll();
  }

  /// Reads a value by key
  Future<String?> read(String key) async {
    return _storage.read(key: key);
  }

  /// Writes a value by key
  Future<void> write(String key, String value) async {
    await _storage.write(key: key, value: value);
  }

  /// Deletes a value by key
  Future<void> delete(String key) async {
    await _storage.delete(key: key);
  }

  /// Checks if a key exists
  Future<bool> containsKey(String key) async {
    return _storage.containsKey(key: key);
  }
}
