import 'package:demiand_ai/core/error/exceptions.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Exceptions', () {
    group('ServerException', () {
      test('should create with default message', () {
        // act
        const exception = ServerException();

        // assert
        expect(exception.message, 'Server error occurred');
        expect(exception.statusCode, isNull);
        expect(exception.toString(), 'ServerException: Server error occurred');
      });

      test('should create with custom message', () {
        // arrange
        const message = 'Custom server error';

        // act
        const exception = ServerException(message);

        // assert
        expect(exception.message, message);
      });

      test('should create with status code using factory', () {
        // arrange
        const statusCode = 500;

        // act
        final exception = ServerException.withStatusCode(statusCode);

        // assert
        expect(exception.statusCode, statusCode);
        expect(exception.message, 'Server error: $statusCode');
      });

      test('should create with status code and custom message', () {
        // arrange
        const statusCode = 404;
        const message = 'Resource not found';

        // act
        final exception = ServerException.withStatusCode(statusCode, message);

        // assert
        expect(exception.statusCode, statusCode);
        expect(exception.message, message);
      });
    });

    group('CacheException', () {
      test('should create with default message', () {
        // act
        const exception = CacheException();

        // assert
        expect(exception.message, 'Cache error occurred');
        expect(exception.toString(), 'CacheException: Cache error occurred');
      });

      test('should create with custom message', () {
        // arrange
        const message = 'Failed to read cache';

        // act
        const exception = CacheException(message);

        // assert
        expect(exception.message, message);
      });
    });

    group('NetworkException', () {
      test('should create with default message', () {
        // act
        const exception = NetworkException();

        // assert
        expect(exception.message, 'Network error occurred');
      });

      test('should create with custom message', () {
        // arrange
        const message = 'No internet connection';

        // act
        const exception = NetworkException(message);

        // assert
        expect(exception.message, message);
      });
    });

    group('AuthException', () {
      test('should create with default message', () {
        // act
        const exception = AuthException();

        // assert
        expect(exception.message, 'Authentication error');
      });

      test('should create with custom message', () {
        // arrange
        const message = 'Invalid credentials';

        // act
        const exception = AuthException(message);

        // assert
        expect(exception.message, message);
      });
    });

    group('UnauthorizedException', () {
      test('should create with default message', () {
        // act
        const exception = UnauthorizedException();

        // assert
        expect(exception.message, 'Unauthorized');
      });
    });

    group('ForbiddenException', () {
      test('should create with default message', () {
        // act
        const exception = ForbiddenException();

        // assert
        expect(exception.message, 'Forbidden');
      });
    });

    group('NotFoundException', () {
      test('should create with default message', () {
        // act
        const exception = NotFoundException();

        // assert
        expect(exception.message, 'Not found');
      });
    });

    group('ValidationException', () {
      test('should create with default message', () {
        // act
        const exception = ValidationException();

        // assert
        expect(exception.message, 'Validation error');
        expect(exception.errors, isEmpty);
      });

      test('should create with field errors using factory', () {
        // arrange
        final errors = {
          'email': ['Invalid email format'],
          'password': ['Password too short', 'Must contain uppercase'],
        };

        // act
        final exception = ValidationException.withErrors(errors);

        // assert
        expect(exception.message, 'Validation error');
        expect(exception.errors, errors);
        expect(exception.errors['email'], contains('Invalid email format'));
        expect(exception.errors['password'], hasLength(2));
      });
    });

    group('UnprocessableException', () {
      test('should create with default message', () {
        // act
        const exception = UnprocessableException();

        // assert
        expect(exception.message, 'Unprocessable entity');
      });
    });

    group('RateLimitException', () {
      test('should create with default message', () {
        // act
        const exception = RateLimitException();

        // assert
        expect(exception.message, 'Rate limit exceeded');
        expect(exception.retryAfter, isNull);
      });

      test('should create with retry after duration using factory', () {
        // arrange
        const retryAfter = Duration(minutes: 5);

        // act
        final exception = RateLimitException.withRetryAfter(retryAfter);

        // assert
        expect(exception.message, 'Rate limit exceeded');
        expect(exception.retryAfter, retryAfter);
      });
    });

    group('TimeoutException', () {
      test('should create with default message', () {
        // act
        const exception = TimeoutException();

        // assert
        expect(exception.message, 'Request timed out');
      });
    });

    group('UnknownException', () {
      test('should create with default message', () {
        // act
        const exception = UnknownException();

        // assert
        expect(exception.message, 'An unknown error occurred');
      });
    });
  });
}
