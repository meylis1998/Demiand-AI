import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/auth/domain/repositories/auth_repository.dart';
import 'package:demiand_ai/features/auth/domain/usecases/reset_password_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late SendPasswordResetEmailUseCase useCase;
  late MockAuthRepository mockRepository;

  setUp(() {
    mockRepository = MockAuthRepository();
    useCase = SendPasswordResetEmailUseCase(mockRepository);
  });

  const tEmail = 'test@example.com';

  group('SendPasswordResetEmailUseCase', () {
    test('should send password reset email successfully', () async {
      // arrange
      when(() => mockRepository.sendPasswordResetEmail(tEmail))
          .thenAnswer((_) async => const Right(null));

      // act
      final result = await useCase(tEmail);

      // assert
      expect(result.isRight(), true);
      verify(() => mockRepository.sendPasswordResetEmail(tEmail)).called(1);
      verifyNoMoreInteractions(mockRepository);
    });

    test('should return ValidationFailure when email is invalid', () async {
      // arrange
      const invalidEmail = 'invalid-email';
      const failure = ValidationFailure('Invalid email format');
      when(() => mockRepository.sendPasswordResetEmail(invalidEmail))
          .thenAnswer((_) async => const Left(failure));

      // act
      final result = await useCase(invalidEmail);

      // assert
      expect(result, const Left(failure));
    });

    test('should return NotFoundFailure when email not registered', () async {
      // arrange
      const failure = NotFoundFailure('Email not found');
      when(() => mockRepository.sendPasswordResetEmail(tEmail))
          .thenAnswer((_) async => const Left(failure));

      // act
      final result = await useCase(tEmail);

      // assert
      expect(result, const Left(failure));
    });

    test('should return ServerFailure when server error occurs', () async {
      // arrange
      const failure = ServerFailure('Failed to send reset email');
      when(() => mockRepository.sendPasswordResetEmail(tEmail))
          .thenAnswer((_) async => const Left(failure));

      // act
      final result = await useCase(tEmail);

      // assert
      expect(result, const Left(failure));
    });

    test('should return NetworkFailure when no internet', () async {
      // arrange
      const failure = NetworkFailure('No internet connection');
      when(() => mockRepository.sendPasswordResetEmail(tEmail))
          .thenAnswer((_) async => const Left(failure));

      // act
      final result = await useCase(tEmail);

      // assert
      expect(result, const Left(failure));
    });
  });
}
