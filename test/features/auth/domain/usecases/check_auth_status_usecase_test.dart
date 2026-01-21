import 'package:demiand_ai/features/auth/domain/repositories/auth_repository.dart';
import 'package:demiand_ai/features/auth/domain/usecases/check_auth_status_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late CheckAuthStatusUseCase useCase;
  late MockAuthRepository mockRepository;

  setUp(() {
    mockRepository = MockAuthRepository();
    useCase = CheckAuthStatusUseCase(mockRepository);
  });

  group('CheckAuthStatusUseCase', () {
    test('should return true when user is authenticated', () async {
      // arrange
      when(() => mockRepository.isAuthenticated())
          .thenAnswer((_) async => true);

      // act
      final result = await useCase();

      // assert
      expect(result, true);
      verify(() => mockRepository.isAuthenticated()).called(1);
      verifyNoMoreInteractions(mockRepository);
    });

    test('should return false when user is not authenticated', () async {
      // arrange
      when(() => mockRepository.isAuthenticated())
          .thenAnswer((_) async => false);

      // act
      final result = await useCase();

      // assert
      expect(result, false);
      verify(() => mockRepository.isAuthenticated()).called(1);
    });

    test('should return false when token is expired', () async {
      // arrange
      when(() => mockRepository.isAuthenticated())
          .thenAnswer((_) async => false);

      // act
      final result = await useCase();

      // assert
      expect(result, false);
    });
  });
}
