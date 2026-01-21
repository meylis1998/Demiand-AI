import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/auth/domain/repositories/auth_repository.dart';
import 'package:demiand_ai/features/auth/domain/usecases/logout_usecase.dart';
import 'package:demiand_ai/shared/domain/usecases/usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late LogoutUseCase useCase;
  late MockAuthRepository mockRepository;

  setUp(() {
    mockRepository = MockAuthRepository();
    useCase = LogoutUseCase(mockRepository);
  });

  group('LogoutUseCase', () {
    test('should return void when logout is successful', () async {
      // arrange
      when(() => mockRepository.logout())
          .thenAnswer((_) async => const Right(null));

      // act
      final result = await useCase(const NoParams());

      // assert
      expect(result.isRight(), true);
      verify(() => mockRepository.logout()).called(1);
      verifyNoMoreInteractions(mockRepository);
    });

    test('should return Failure when logout fails', () async {
      // arrange
      const failure = ServerFailure('Failed to logout');
      when(() => mockRepository.logout())
          .thenAnswer((_) async => const Left(failure));

      // act
      final result = await useCase(const NoParams());

      // assert
      expect(result, const Left(failure));
      verify(() => mockRepository.logout()).called(1);
    });

    test('should return NetworkFailure when no internet during logout',
        () async {
      // arrange
      const failure = NetworkFailure('No internet connection');
      when(() => mockRepository.logout())
          .thenAnswer((_) async => const Left(failure));

      // act
      final result = await useCase(const NoParams());

      // assert
      expect(result, const Left(failure));
    });
  });
}
