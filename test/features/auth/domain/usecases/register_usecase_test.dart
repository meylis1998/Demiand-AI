import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/auth/domain/entities/auth_token.dart';
import 'package:demiand_ai/features/auth/domain/entities/auth_user.dart';
import 'package:demiand_ai/features/auth/domain/repositories/auth_repository.dart';
import 'package:demiand_ai/features/auth/domain/usecases/register_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late RegisterUseCase useCase;
  late MockAuthRepository mockRepository;

  setUp(() {
    mockRepository = MockAuthRepository();
    useCase = RegisterUseCase(mockRepository);
  });

  const tRegistrationData = RegistrationData(
    email: 'newuser@example.com',
    password: 'SecurePass123',
    name: 'New User',
    phoneNumber: '+1234567890',
  );

  final tUser = AuthUser(
    id: '1',
    email: 'newuser@example.com',
    name: 'New User',
    phoneNumber: '+1234567890',
    isEmailVerified: false,
    createdAt: DateTime(2024, 1, 1),
  );

  group('RegisterUseCase', () {
    test('should return AuthUser when registration is successful', () async {
      // arrange
      when(() => mockRepository.register(tRegistrationData))
          .thenAnswer((_) async => Right(tUser));

      // act
      final result = await useCase(tRegistrationData);

      // assert
      expect(result, Right(tUser));
      verify(() => mockRepository.register(tRegistrationData)).called(1);
      verifyNoMoreInteractions(mockRepository);
    });

    test('should return ValidationFailure when email already exists', () async {
      // arrange
      const failure = ValidationFailure('Email already in use');
      when(() => mockRepository.register(tRegistrationData))
          .thenAnswer((_) async => const Left(failure));

      // act
      final result = await useCase(tRegistrationData);

      // assert
      expect(result, const Left(failure));
      verify(() => mockRepository.register(tRegistrationData)).called(1);
    });

    test('should return ValidationFailure when password is too weak', () async {
      // arrange
      const weakPasswordData = RegistrationData(
        email: 'test@example.com',
        password: '123',
        name: 'Test',
      );
      const failure = ValidationFailure('Password is too weak');
      when(() => mockRepository.register(weakPasswordData))
          .thenAnswer((_) async => const Left(failure));

      // act
      final result = await useCase(weakPasswordData);

      // assert
      expect(result, const Left(failure));
    });

    test('should return ServerFailure when server error occurs', () async {
      // arrange
      const failure = ServerFailure('Server error');
      when(() => mockRepository.register(tRegistrationData))
          .thenAnswer((_) async => const Left(failure));

      // act
      final result = await useCase(tRegistrationData);

      // assert
      expect(result, const Left(failure));
    });

    test('should return NetworkFailure when no internet', () async {
      // arrange
      const failure = NetworkFailure('No internet connection');
      when(() => mockRepository.register(tRegistrationData))
          .thenAnswer((_) async => const Left(failure));

      // act
      final result = await useCase(tRegistrationData);

      // assert
      expect(result, const Left(failure));
    });

    test('should handle registration without phone number', () async {
      // arrange
      const dataWithoutPhone = RegistrationData(
        email: 'test@example.com',
        password: 'SecurePass123',
        name: 'Test User',
      );
      final userWithoutPhone = AuthUser(
        id: '2',
        email: 'test@example.com',
        name: 'Test User',
        isEmailVerified: false,
        createdAt: DateTime(2024, 1, 1),
      );
      when(() => mockRepository.register(dataWithoutPhone))
          .thenAnswer((_) async => Right(userWithoutPhone));

      // act
      final result = await useCase(dataWithoutPhone);

      // assert
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not fail'),
        (user) => expect(user.phoneNumber, isNull),
      );
    });
  });
}
