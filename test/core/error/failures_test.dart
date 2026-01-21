import 'package:demiand_ai/core/error/failures.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Failure', () {
    group('ServerFailure', () {
      test('should create with default message', () {
        // act
        const failure = ServerFailure();

        // assert
        expect(failure.message, 'Server error occurred');
      });

      test('should create with custom message', () {
        // arrange
        const message = 'Custom server error';

        // act
        const failure = ServerFailure(message);

        // assert
        expect(failure.message, message);
      });

      test('should be equatable', () {
        // arrange
        const failure1 = ServerFailure('Error');
        const failure2 = ServerFailure('Error');
        const failure3 = ServerFailure('Different error');

        // assert
        expect(failure1, failure2);
        expect(failure1, isNot(failure3));
      });
    });

    group('NetworkFailure', () {
      test('should create with default message', () {
        // act
        const failure = NetworkFailure();

        // assert
        expect(failure.message, 'No internet connection');
      });

      test('should create with custom message', () {
        // arrange
        const message = 'Network unavailable';

        // act
        const failure = NetworkFailure(message);

        // assert
        expect(failure.message, message);
      });

      test('should be equatable', () {
        // arrange
        const failure1 = NetworkFailure('Error');
        const failure2 = NetworkFailure('Error');

        // assert
        expect(failure1, failure2);
      });
    });

    group('CacheFailure', () {
      test('should create with default message', () {
        // act
        const failure = CacheFailure();

        // assert
        expect(failure.message, 'Cache error occurred');
      });

      test('should create with custom message', () {
        // arrange
        const message = 'Cache read error';

        // act
        const failure = CacheFailure(message);

        // assert
        expect(failure.message, message);
      });
    });

    group('ValidationFailure', () {
      test('should create with default message', () {
        // act
        const failure = ValidationFailure();

        // assert
        expect(failure.message, 'Validation failed');
        expect(failure.errors, isEmpty);
      });

      test('should create with custom message', () {
        // arrange
        const message = 'Invalid input';

        // act
        const failure = ValidationFailure(message);

        // assert
        expect(failure.message, message);
      });

      test('should create with field errors using factory', () {
        // arrange
        final errors = {
          'email': ['Invalid email format'],
          'password': ['Password too short'],
        };

        // act
        final failure = ValidationFailure.withErrors(errors);

        // assert
        expect(failure.message, 'Validation failed');
        expect(failure.errors, errors);
        expect(failure.errors['email'], contains('Invalid email format'));
      });

      test('should include errors in props for equality', () {
        // arrange
        final failure1 = ValidationFailure.withErrors({
          'email': ['Invalid'],
        });
        final failure2 = ValidationFailure.withErrors({
          'email': ['Invalid'],
        });
        final failure3 = ValidationFailure.withErrors({
          'email': ['Different'],
        });

        // assert
        expect(failure1, failure2);
        expect(failure1, isNot(failure3));
      });
    });

    group('AuthFailure', () {
      test('should create with default message', () {
        // act
        const failure = AuthFailure();

        // assert
        expect(failure.message, 'Authentication failed');
      });

      test('should create with custom message', () {
        // arrange
        const message = 'Invalid credentials';

        // act
        const failure = AuthFailure(message);

        // assert
        expect(failure.message, message);
      });
    });

    group('NotFoundFailure', () {
      test('should create with default message', () {
        // act
        const failure = NotFoundFailure();

        // assert
        expect(failure.message, 'Resource not found');
      });

      test('should create with custom message', () {
        // arrange
        const message = 'User not found';

        // act
        const failure = NotFoundFailure(message);

        // assert
        expect(failure.message, message);
      });
    });

    group('ForbiddenFailure', () {
      test('should create with default message', () {
        // act
        const failure = ForbiddenFailure();

        // assert
        expect(failure.message, 'Access forbidden');
      });

      test('should create with custom message', () {
        // arrange
        const message = 'Insufficient permissions';

        // act
        const failure = ForbiddenFailure(message);

        // assert
        expect(failure.message, message);
      });
    });

    group('RateLimitFailure', () {
      test('should create with default message', () {
        // act
        const failure = RateLimitFailure();

        // assert
        expect(failure.message, 'Rate limit exceeded');
      });

      test('should create with custom message', () {
        // arrange
        const message = 'Too many requests, try again later';

        // act
        const failure = RateLimitFailure(message);

        // assert
        expect(failure.message, message);
      });
    });

    group('TimeoutFailure', () {
      test('should create with default message', () {
        // act
        const failure = TimeoutFailure();

        // assert
        expect(failure.message, 'Operation timed out');
      });

      test('should create with custom message', () {
        // arrange
        const message = 'Request timeout after 30 seconds';

        // act
        const failure = TimeoutFailure(message);

        // assert
        expect(failure.message, message);
      });
    });

    group('UnknownFailure', () {
      test('should create with default message', () {
        // act
        const failure = UnknownFailure();

        // assert
        expect(failure.message, 'An unknown error occurred');
      });

      test('should create with custom message', () {
        // arrange
        const message = 'Something went wrong';

        // act
        const failure = UnknownFailure(message);

        // assert
        expect(failure.message, message);
      });
    });
  });
}
