import 'dart:async';

import 'package:demiand_ai/core/error/exceptions.dart';
import 'package:demiand_ai/core/error/failures.dart';
import 'package:flutter/foundation.dart';

/// Handles errors throughout the application
class ErrorHandler {
  /// Private constructor
  ErrorHandler._();

  /// Singleton instance
  static final ErrorHandler instance = ErrorHandler._();

  /// Stream controller for error events
  final _errorController = StreamController<Failure>.broadcast();

  /// Stream of error events
  Stream<Failure> get errorStream => _errorController.stream;

  /// Handles an exception and converts it to a Failure
  Failure handleException(Object exception, [StackTrace? stackTrace]) {
    if (kDebugMode) {
      debugPrint('Error: $exception');
      if (stackTrace != null) {
        debugPrint('StackTrace: $stackTrace');
      }
    }

    final failure = _mapExceptionToFailure(exception);
    _errorController.add(failure);
    return failure;
  }

  /// Maps an exception to its corresponding Failure
  Failure _mapExceptionToFailure(Object exception) {
    if (exception is ServerException) {
      return ServerFailure(exception.message);
    }
    if (exception is CacheException) {
      return CacheFailure(exception.message);
    }
    if (exception is NetworkException) {
      return const NetworkFailure();
    }
    if (exception is UnauthorizedException) {
      return AuthFailure(exception.message);
    }
    if (exception is ForbiddenException) {
      return ForbiddenFailure(exception.message);
    }
    if (exception is NotFoundException) {
      return NotFoundFailure(exception.message);
    }
    if (exception is ValidationException) {
      return ValidationFailure(exception.message);
    }
    if (exception is RateLimitException) {
      return RateLimitFailure(exception.message);
    }
    if (exception is TimeoutException) {
      return const TimeoutFailure();
    }
    if (exception is AppException) {
      return UnknownFailure(exception.message);
    }
    return UnknownFailure(exception.toString());
  }

  /// Disposes the error handler
  void dispose() {
    _errorController.close();
  }
}

/// Extension to run operations safely and return Either<Failure, T>
extension SafeExecution<T> on Future<T> {
  /// Executes the future and catches any exceptions
  Future<T> catchFailure(void Function(Failure failure) onFailure) async {
    try {
      return await this;
    } catch (e, stackTrace) {
      final failure = ErrorHandler.instance.handleException(e, stackTrace);
      onFailure(failure);
      rethrow;
    }
  }
}
