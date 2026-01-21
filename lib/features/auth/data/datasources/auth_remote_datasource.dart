import 'package:demiand_ai/core/api/api_client.dart';
import 'package:demiand_ai/core/api/api_endpoints.dart';
import 'package:demiand_ai/features/auth/data/models/auth_token_model.dart';
import 'package:demiand_ai/features/auth/data/models/auth_user_model.dart';

/// Remote data source for authentication
abstract class AuthRemoteDataSource {
  /// Logs in with email and password
  Future<AuthResponse> login(String email, String password);

  /// Registers a new user
  Future<AuthResponse> register({
    required String email,
    required String password,
    required String name,
    String? phoneNumber,
  });

  /// Logs out the current user
  Future<void> logout(String accessToken);

  /// Gets the current user profile
  Future<AuthUserModel> getCurrentUser(String accessToken);

  /// Refreshes the access token
  Future<AuthTokenModel> refreshToken(String refreshToken);

  /// Sends a password reset email
  Future<void> sendPasswordResetEmail(String email);

  /// Resets password with token
  Future<void> resetPassword(String token, String newPassword);

  /// Verifies email with token
  Future<void> verifyEmail(String token);

  /// Resends email verification
  Future<void> resendEmailVerification(String accessToken);

  /// Updates user profile
  Future<AuthUserModel> updateProfile({
    required String accessToken,
    String? name,
    String? phoneNumber,
  });

  /// Updates user password
  Future<void> updatePassword({
    required String accessToken,
    required String currentPassword,
    required String newPassword,
  });

  /// Deletes user account
  Future<void> deleteAccount(String accessToken);
}

/// Response containing both token and user
class AuthResponse {
  /// Creates an AuthResponse
  const AuthResponse({
    required this.token,
    required this.user,
  });

  /// The authentication token
  final AuthTokenModel token;

  /// The authenticated user
  final AuthUserModel user;
}

/// Implementation of AuthRemoteDataSource
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  /// Creates an AuthRemoteDataSourceImpl
  AuthRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<AuthResponse> login(String email, String password) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      ApiEndpoints.login,
      data: {
        'email': email,
        'password': password,
      },
    );

    return AuthResponse(
      token: AuthTokenModel.fromJson(
        response['token'] as Map<String, dynamic>,
      ),
      user: AuthUserModel.fromJson(
        response['user'] as Map<String, dynamic>,
      ),
    );
  }

  @override
  Future<AuthResponse> register({
    required String email,
    required String password,
    required String name,
    String? phoneNumber,
  }) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      ApiEndpoints.register,
      data: {
        'email': email,
        'password': password,
        'name': name,
        'phone_number': ?phoneNumber,
      },
    );

    return AuthResponse(
      token: AuthTokenModel.fromJson(
        response['token'] as Map<String, dynamic>,
      ),
      user: AuthUserModel.fromJson(
        response['user'] as Map<String, dynamic>,
      ),
    );
  }

  @override
  Future<void> logout(String accessToken) async {
    await _apiClient.post<void>(
      ApiEndpoints.logout,
    );
  }

  @override
  Future<AuthUserModel> getCurrentUser(String accessToken) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      ApiEndpoints.me,
    );

    return AuthUserModel.fromJson(response);
  }

  @override
  Future<AuthTokenModel> refreshToken(String refreshToken) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      ApiEndpoints.refreshToken,
      data: {
        'refresh_token': refreshToken,
      },
    );

    return AuthTokenModel.fromJson(response);
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    await _apiClient.post<void>(
      ApiEndpoints.forgotPassword,
      data: {'email': email},
    );
  }

  @override
  Future<void> resetPassword(String token, String newPassword) async {
    await _apiClient.post<void>(
      ApiEndpoints.resetPassword,
      data: {
        'token': token,
        'password': newPassword,
      },
    );
  }

  @override
  Future<void> verifyEmail(String token) async {
    await _apiClient.post<void>(
      ApiEndpoints.verifyEmail,
      data: {'token': token},
    );
  }

  @override
  Future<void> resendEmailVerification(String accessToken) async {
    await _apiClient.post<void>(
      ApiEndpoints.resendVerification,
    );
  }

  @override
  Future<AuthUserModel> updateProfile({
    required String accessToken,
    String? name,
    String? phoneNumber,
  }) async {
    final response = await _apiClient.patch<Map<String, dynamic>>(
      ApiEndpoints.updateProfile,
      data: {
        'name': ?name,
        'phone_number': ?phoneNumber,
      },
    );

    return AuthUserModel.fromJson(response);
  }

  @override
  Future<void> updatePassword({
    required String accessToken,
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
  Future<void> deleteAccount(String accessToken) async {
    await _apiClient.delete<void>(
      ApiEndpoints.deleteAccount,
    );
  }
}
