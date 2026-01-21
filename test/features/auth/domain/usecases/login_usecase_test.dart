import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/auth/domain/entities/auth_token.dart';
import 'package:demiand_ai/features/auth/domain/entities/auth_user.dart';
import 'package:demiand_ai/features/auth/domain/repositories/auth_repository.dart';
import 'package:demiand_ai/features/auth/domain/usecases/login_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late LoginUseCase useCase;
  late MockAuthRepository mockRepository;

  setUp(() {
    mockRepository = MockAuthRepository();
    useCase = LoginUseCase(mockRepository);
  });

  const tCredentials = AuthCredentials(
    email: 'test@example.com',
    password: 'password123',
  );

  final tUser = AuthUser(
    id: '1',
    email: 'test@example.com',
    name: 'Test User',
    isEmailVerified: true,
    createdAt: DateTime(2024, 1, 1),
  );

  group('LoginUseCase', () {
    test('should return AuthUser when login is successful', () async {
      // arrange
      when(() => mockRepository.login(tCredentials))
          .thenAnswer((_) async => Right(tUser));

      // act
      final result = await useCase(tCredentials);

      // assert
      expect(result, Right(tUser));
      verify(() => mockRepository.login(tCredentials)).called(1);
      verifyNoMoreInteractions(mockRepository);
    });

    test('should return AuthFailure when credentials are invalid', () async {
      // arrange
      const failure = AuthFailure('Invalid email or password');
      when(() => mockRepository.login(tCredentials))
          .thenAnswer((_) async => const Left(failure));

      // act
      final result = await useCase(tCredentials);

      // assert
      expect(result, const Left(failure));
      verify(() => mockRepository.login(tCredentials)).called(1);
    });

    test('should return ServerFailure when server error occurs', () async {
      // arrange
      const failure = ServerFailure('Server error');
      when(() => mockRepository.login(tCredentials))
          .thenAnswer((_) async => const Left(failure));

      // act
      final result = await useCase(tCredentials);

      // assert
      expect(result, const Left(failure));
    });

    test('should return NetworkFailure when no internet connection', () async {
      // arrange
      const failure = NetworkFailure('No internet connection');
      when(() => mockRepository.login(tCredentials))
          .thenAnswer((_) async => const Left(failure));

      // act
      final result = await useCase(tCredentials);

      // assert
      expect(result, const Left(failure));
    });

    test('should pass credentials to repository correctly', () async {
      // arrange
      const credentials = AuthCredentials(
        email: 'another@test.com',
        password: 'differentPassword',
      );
      when(() => mockRepository.login(credentials))
          .thenAnswer((_) async => Right(tUser));

      // act
      await useCase(credentials);

      // assert
      verify(() => mockRepository.login(credentials)).called(1);
    });
  });
}
