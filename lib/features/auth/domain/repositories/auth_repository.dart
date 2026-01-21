import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/auth/domain/entities/auth_token.dart';
import 'package:demiand_ai/features/auth/domain/entities/auth_user.dart';
import 'package:fpdart/fpdart.dart';

/// Repository interface for authentication operations
abstract class AuthRepository {
  /// Logs in a user with email and password
  Future<Either<Failure, AuthUser>> login(AuthCredentials credentials);

  /// Registers a new user
  Future<Either<Failure, AuthUser>> register(RegistrationData data);

  /// Logs out the current user
  Future<Either<Failure, void>> logout();

  /// Gets the current authenticated user
  Future<Either<Failure, AuthUser?>> getCurrentUser();

  /// Refreshes the access token
  Future<Either<Failure, AuthToken>> refreshToken();

  /// Sends a password reset email
  Future<Either<Failure, void>> sendPasswordResetEmail(String email);

  /// Resets password with token
  Future<Either<Failure, void>> resetPassword(PasswordUpdateData data);

  /// Checks if user is authenticated
  Future<bool> isAuthenticated();

  /// Gets stored auth tokens
  Future<Either<Failure, AuthToken?>> getStoredTokens();

  /// Verifies email with token
  Future<Either<Failure, void>> verifyEmail(String token);

  /// Resends email verification
  Future<Either<Failure, void>> resendEmailVerification();

  /// Updates user profile
  Future<Either<Failure, AuthUser>> updateProfile({
    String? name,
    String? phoneNumber,
  });

  /// Updates user password
  Future<Either<Failure, void>> updatePassword({
    required String currentPassword,
    required String newPassword,
  });

  /// Deletes user account
  Future<Either<Failure, void>> deleteAccount();

  /// Stream of auth state changes
  Stream<AuthUser?> get authStateChanges;
}
