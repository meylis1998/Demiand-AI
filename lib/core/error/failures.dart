import 'package:equatable/equatable.dart';

/// Base class for all failures in the application
abstract class Failure extends Equatable {
  /// Creates a Failure with an optional message
  const Failure([this.message = 'An unexpected error occurred']);

  /// The failure message
  final String message;

  @override
  List<Object?> get props => [message];
}

/// Failure related to server errors
class ServerFailure extends Failure {
  /// Creates a ServerFailure
  const ServerFailure([super.message = 'Server error occurred']);
}

/// Failure related to cache operations
class CacheFailure extends Failure {
  /// Creates a CacheFailure
  const CacheFailure([super.message = 'Cache error occurred']);
}

/// Failure related to network connectivity
class NetworkFailure extends Failure {
  /// Creates a NetworkFailure
  const NetworkFailure([super.message = 'No internet connection']);
}

/// Failure related to authentication
class AuthFailure extends Failure {
  /// Creates an AuthFailure
  const AuthFailure([super.message = 'Authentication failed']);
}

/// Failure related to validation
class ValidationFailure extends Failure {
  /// Creates a ValidationFailure
  const ValidationFailure([
    super.message = 'Validation failed',
    this.errors = const {},
  ]);

  /// Creates a ValidationFailure with field errors
  factory ValidationFailure.withErrors(Map<String, List<String>> errors) {
    return ValidationFailure('Validation failed', errors);
  }

  /// Field-specific validation errors
  final Map<String, List<String>> errors;

  @override
  List<Object?> get props => [message, errors];
}

/// Failure when a requested resource is not found
class NotFoundFailure extends Failure {
  /// Creates a NotFoundFailure
  const NotFoundFailure([super.message = 'Resource not found']);
}

/// Failure when access is forbidden
class ForbiddenFailure extends Failure {
  /// Creates a ForbiddenFailure
  const ForbiddenFailure([super.message = 'Access forbidden']);
}

/// Failure when rate limit is exceeded
class RateLimitFailure extends Failure {
  /// Creates a RateLimitFailure
  const RateLimitFailure([super.message = 'Rate limit exceeded']);
}

/// Failure when operation times out
class TimeoutFailure extends Failure {
  /// Creates a TimeoutFailure
  const TimeoutFailure([super.message = 'Operation timed out']);
}

/// Unknown failure
class UnknownFailure extends Failure {
  /// Creates an UnknownFailure
  const UnknownFailure([super.message = 'An unknown error occurred']);
}
