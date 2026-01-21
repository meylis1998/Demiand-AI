import 'dart:async';

import 'package:demiand_ai/core/error/exceptions.dart';
import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/core/network/network_info.dart';
import 'package:demiand_ai/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:demiand_ai/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:demiand_ai/features/auth/data/models/auth_user_model.dart';
import 'package:demiand_ai/features/auth/domain/entities/auth_token.dart';
import 'package:demiand_ai/features/auth/domain/entities/auth_user.dart';
import 'package:demiand_ai/features/auth/domain/repositories/auth_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Implementation of AuthRepository
class AuthRepositoryImpl implements AuthRepository {
  /// Creates an AuthRepositoryImpl
  AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required AuthLocalDataSource localDataSource,
    required NetworkInfo networkInfo,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource,
        _networkInfo = networkInfo;

  final AuthRemoteDataSource _remoteDataSource;
  final AuthLocalDataSource _localDataSource;
  final NetworkInfo _networkInfo;

  final StreamController<AuthUser?> _authStateController =
      StreamController<AuthUser?>.broadcast();

  @override
  Stream<AuthUser?> get authStateChanges => _authStateController.stream;

  @override
  Future<Either<Failure, AuthUser>> login(AuthCredentials credentials) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final response = await _remoteDataSource.login(
        credentials.email,
        credentials.password,
      );

      await _localDataSource.saveTokens(response.token);
      await _localDataSource.saveUser(response.user);

      _authStateController.add(response.user);

      return Right(response.user);
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on ValidationException catch (e) {
      return Left(ValidationFailure(e.message, e.errors));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AuthUser>> register(RegistrationData data) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final response = await _remoteDataSource.register(
        email: data.email,
        password: data.password,
        name: data.name,
        phoneNumber: data.phoneNumber,
      );

      await _localDataSource.saveTokens(response.token);
      await _localDataSource.saveUser(response.user);

      _authStateController.add(response.user);

      return Right(response.user);
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on ValidationException catch (e) {
      return Left(ValidationFailure(e.message, e.errors));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      final tokens = await _localDataSource.getTokens();
      if (tokens != null && await _networkInfo.isConnected) {
        try {
          await _remoteDataSource.logout(tokens.accessToken);
        } catch (_) {
          // Ignore remote logout errors, still clear local data
        }
      }

      await _localDataSource.clearAuthData();
      _authStateController.add(null);

      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AuthUser?>> getCurrentUser() async {
    try {
      // First try to get cached user
      final cachedUser = await _localDataSource.getUser();

      if (await _networkInfo.isConnected) {
        final tokens = await _localDataSource.getTokens();
        if (tokens != null) {
          try {
            final freshUser = await _remoteDataSource.getCurrentUser(
              tokens.accessToken,
            );
            await _localDataSource.saveUser(freshUser);
            return Right(freshUser);
          } on UnauthorizedException {
            // Token expired, try to refresh
            final refreshResult = await refreshToken();
            return refreshResult.fold(
              (failure) {
                // Refresh failed, clear auth and return cached if available
                _localDataSource.clearAuthData();
                _authStateController.add(null);
                return Right(cachedUser);
              },
              (newToken) async {
                // Retry with new token
                try {
                  final freshUser = await _remoteDataSource.getCurrentUser(
                    newToken.accessToken,
                  );
                  await _localDataSource.saveUser(freshUser);
                  return Right(freshUser);
                } catch (_) {
                  return Right(cachedUser);
                }
              },
            );
          } catch (_) {
            // Network error, return cached user
            return Right(cachedUser);
          }
        }
      }

      return Right(cachedUser);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AuthToken>> refreshToken() async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final tokens = await _localDataSource.getTokens();
      if (tokens == null) {
        return const Left(AuthFailure('No refresh token available'));
      }

      final newToken = await _remoteDataSource.refreshToken(
        tokens.refreshToken,
      );

      await _localDataSource.saveTokens(newToken);

      return Right(newToken);
    } on AuthException catch (e) {
      await _localDataSource.clearAuthData();
      _authStateController.add(null);
      return Left(AuthFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> sendPasswordResetEmail(String email) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      await _remoteDataSource.sendPasswordResetEmail(email);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on ValidationException catch (e) {
      return Left(ValidationFailure(e.message, e.errors));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> resetPassword(PasswordUpdateData data) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      await _remoteDataSource.resetPassword(data.token, data.newPassword);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on ValidationException catch (e) {
      return Left(ValidationFailure(e.message, e.errors));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<bool> isAuthenticated() async {
    return _localDataSource.isLoggedIn();
  }

  @override
  Future<Either<Failure, AuthToken?>> getStoredTokens() async {
    try {
      final tokens = await _localDataSource.getTokens();
      return Right(tokens);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> verifyEmail(String token) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      await _remoteDataSource.verifyEmail(token);

      // Update cached user's email verification status
      final cachedUser = await _localDataSource.getUser();
      if (cachedUser != null) {
        final updatedUser = AuthUserModel(
          id: cachedUser.id,
          email: cachedUser.email,
          name: cachedUser.name,
          avatarUrl: cachedUser.avatarUrl,
          phoneNumber: cachedUser.phoneNumber,
          isEmailVerified: true,
          createdAt: cachedUser.createdAt,
        );
        await _localDataSource.saveUser(updatedUser);
        _authStateController.add(updatedUser);
      }

      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> resendEmailVerification() async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final tokens = await _localDataSource.getTokens();
      if (tokens == null) {
        return const Left(AuthFailure('Not authenticated'));
      }

      await _remoteDataSource.resendEmailVerification(tokens.accessToken);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AuthUser>> updateProfile({
    String? name,
    String? phoneNumber,
  }) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final tokens = await _localDataSource.getTokens();
      if (tokens == null) {
        return const Left(AuthFailure('Not authenticated'));
      }

      final updatedUser = await _remoteDataSource.updateProfile(
        accessToken: tokens.accessToken,
        name: name,
        phoneNumber: phoneNumber,
      );

      await _localDataSource.saveUser(updatedUser);
      _authStateController.add(updatedUser);

      return Right(updatedUser);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on ValidationException catch (e) {
      return Left(ValidationFailure(e.message, e.errors));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final tokens = await _localDataSource.getTokens();
      if (tokens == null) {
        return const Left(AuthFailure('Not authenticated'));
      }

      await _remoteDataSource.updatePassword(
        accessToken: tokens.accessToken,
        currentPassword: currentPassword,
        newPassword: newPassword,
      );

      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on ValidationException catch (e) {
      return Left(ValidationFailure(e.message, e.errors));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteAccount() async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final tokens = await _localDataSource.getTokens();
      if (tokens == null) {
        return const Left(AuthFailure('Not authenticated'));
      }

      await _remoteDataSource.deleteAccount(tokens.accessToken);
      await _localDataSource.clearAuthData();
      _authStateController.add(null);

      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  /// Disposes resources
  void dispose() {
    _authStateController.close();
  }
}
