/// Base class for all exceptions in the application
abstract class AppException implements Exception {
  /// Creates an AppException with an optional message
  const AppException([this.message = 'An unexpected error occurred']);

  /// The exception message
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// Exception for server-related errors
class ServerException extends AppException {
  /// Creates a ServerException
  const ServerException([
    super.message = 'Server error occurred',
    this.statusCode,
  ]);

  /// Creates a ServerException with status code
  factory ServerException.withStatusCode(int statusCode, [String? message]) {
    return ServerException(
      message ?? 'Server error: $statusCode',
      statusCode,
    );
  }

  /// HTTP status code
  final int? statusCode;
}

/// Exception for cache-related errors
class CacheException extends AppException {
  /// Creates a CacheException
  const CacheException([super.message = 'Cache error occurred']);
}

/// Exception for network-related errors
class NetworkException extends AppException {
  /// Creates a NetworkException
  const NetworkException([super.message = 'Network error occurred']);
}

/// Exception for authentication errors
class AuthException extends AppException {
  /// Creates an AuthException
  const AuthException([super.message = 'Authentication error']);
}

/// Exception when token is invalid or expired
class UnauthorizedException extends AppException {
  /// Creates an UnauthorizedException
  const UnauthorizedException([super.message = 'Unauthorized']);
}

/// Exception when access is forbidden
class ForbiddenException extends AppException {
  /// Creates a ForbiddenException
  const ForbiddenException([super.message = 'Forbidden']);
}

/// Exception when a resource is not found
class NotFoundException extends AppException {
  /// Creates a NotFoundException
  const NotFoundException([super.message = 'Not found']);
}

/// Exception for validation errors
class ValidationException extends AppException {
  /// Creates a ValidationException
  const ValidationException([
    super.message = 'Validation error',
    this.errors = const {},
  ]);

  /// Creates a ValidationException with field errors
  factory ValidationException.withErrors(Map<String, List<String>> errors) {
    return ValidationException('Validation error', errors);
  }

  /// Field-specific validation errors
  final Map<String, List<String>> errors;
}

/// Exception when request cannot be processed
class UnprocessableException extends AppException {
  /// Creates an UnprocessableException
  const UnprocessableException([super.message = 'Unprocessable entity']);
}

/// Exception when rate limit is exceeded
class RateLimitException extends AppException {
  /// Creates a RateLimitException
  const RateLimitException([
    super.message = 'Rate limit exceeded',
    this.retryAfter,
  ]);

  /// Creates a RateLimitException with retry after duration
  factory RateLimitException.withRetryAfter(Duration retryAfter) {
    return RateLimitException('Rate limit exceeded', retryAfter);
  }

  /// Duration after which to retry
  final Duration? retryAfter;
}

/// Exception for timeout errors
class TimeoutException extends AppException {
  /// Creates a TimeoutException
  const TimeoutException([super.message = 'Request timed out']);
}

/// Unknown exception
class UnknownException extends AppException {
  /// Creates an UnknownException
  const UnknownException([super.message = 'An unknown error occurred']);
}
