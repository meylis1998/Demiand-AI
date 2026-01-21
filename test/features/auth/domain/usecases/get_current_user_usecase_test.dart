import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/auth/domain/entities/auth_user.dart';
import 'package:demiand_ai/features/auth/domain/repositories/auth_repository.dart';
import 'package:demiand_ai/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:demiand_ai/shared/domain/usecases/usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late GetCurrentUserUseCase useCase;
  late MockAuthRepository mockRepository;

  setUp(() {
    mockRepository = MockAuthRepository();
    useCase = GetCurrentUserUseCase(mockRepository);
  });

  final tUser = AuthUser(
    id: '1',
    email: 'test@example.com',
    name: 'Test User',
    isEmailVerified: true,
    createdAt: DateTime(2024, 1, 1),
  );

  group('GetCurrentUserUseCase', () {
    test('should return AuthUser when user is logged in', () async {
      // arrange
      when(() => mockRepository.getCurrentUser())
          .thenAnswer((_) async => Right(tUser));

      // act
      final result = await useCase(const NoParams());

      // assert
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not fail'),
        (user) {
          expect(user, tUser);
          expect(user?.email, 'test@example.com');
          expect(user?.name, 'Test User');
        },
      );
      verify(() => mockRepository.getCurrentUser()).called(1);
      verifyNoMoreInteractions(mockRepository);
    });

    test('should return null when no user is logged in', () async {
      // arrange
      when(() => mockRepository.getCurrentUser())
          .thenAnswer((_) async => const Right(null));

      // act
      final result = await useCase(const NoParams());

      // assert
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not fail'),
        (user) => expect(user, isNull),
      );
    });

    test('should return ServerFailure when server error occurs', () async {
      // arrange
      const failure = ServerFailure('Failed to get user');
      when(() => mockRepository.getCurrentUser())
          .thenAnswer((_) async => const Left(failure));

      // act
      final result = await useCase(const NoParams());

      // assert
      expect(result, const Left(failure));
    });

    test('should return CacheFailure when cache error occurs', () async {
      // arrange
      const failure = CacheFailure('Failed to read from cache');
      when(() => mockRepository.getCurrentUser())
          .thenAnswer((_) async => const Left(failure));

      // act
      final result = await useCase(const NoParams());

      // assert
      expect(result, const Left(failure));
    });

    test('should return user with verified email status', () async {
      // arrange
      final verifiedUser = AuthUser(
        id: '1',
        email: 'verified@example.com',
        name: 'Verified User',
        isEmailVerified: true,
        createdAt: DateTime(2024, 1, 1),
      );
      when(() => mockRepository.getCurrentUser())
          .thenAnswer((_) async => Right(verifiedUser));

      // act
      final result = await useCase(const NoParams());

      // assert
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not fail'),
        (user) => expect(user?.isEmailVerified, true),
      );
    });

    test('should return user with unverified email status', () async {
      // arrange
      final unverifiedUser = AuthUser(
        id: '2',
        email: 'unverified@example.com',
        name: 'Unverified User',
        isEmailVerified: false,
        createdAt: DateTime(2024, 1, 1),
      );
      when(() => mockRepository.getCurrentUser())
          .thenAnswer((_) async => Right(unverifiedUser));

      // act
      final result = await useCase(const NoParams());

      // assert
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not fail'),
        (user) => expect(user?.isEmailVerified, false),
      );
    });
  });
}
