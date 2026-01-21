import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/recipes/domain/repositories/recipe_repository.dart';
import 'package:demiand_ai/features/recipes/domain/usecases/toggle_favorite_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockRecipeRepository extends Mock implements RecipeRepository {}

void main() {
  late ToggleFavoriteUseCase useCase;
  late MockRecipeRepository mockRepository;

  setUp(() {
    mockRepository = MockRecipeRepository();
    useCase = ToggleFavoriteUseCase(mockRepository);
  });

  const tRecipeId = 'recipe-123';

  group('ToggleFavoriteUseCase', () {
    group('when adding to favorites', () {
      const params = ToggleFavoriteParams(
        recipeId: tRecipeId,
        isFavorite: false,
      );

      test('should call addToFavorites when isFavorite is false', () async {
        // arrange
        when(() => mockRepository.addToFavorites(tRecipeId))
            .thenAnswer((_) async => const Right(null));

        // act
        final result = await useCase(params);

        // assert
        expect(result.isRight(), true);
        verify(() => mockRepository.addToFavorites(tRecipeId)).called(1);
        verifyNever(() => mockRepository.removeFromFavorites(any()));
      });

      test('should return failure when addToFavorites fails', () async {
        // arrange
        const failure = ServerFailure('Failed to add favorite');
        when(() => mockRepository.addToFavorites(tRecipeId))
            .thenAnswer((_) async => const Left(failure));

        // act
        final result = await useCase(params);

        // assert
        expect(result, const Left(failure));
      });
    });

    group('when removing from favorites', () {
      const params = ToggleFavoriteParams(
        recipeId: tRecipeId,
        isFavorite: true,
      );

      test('should call removeFromFavorites when isFavorite is true', () async {
        // arrange
        when(() => mockRepository.removeFromFavorites(tRecipeId))
            .thenAnswer((_) async => const Right(null));

        // act
        final result = await useCase(params);

        // assert
        expect(result.isRight(), true);
        verify(() => mockRepository.removeFromFavorites(tRecipeId)).called(1);
        verifyNever(() => mockRepository.addToFavorites(any()));
      });

      test('should return failure when removeFromFavorites fails', () async {
        // arrange
        const failure = NotFoundFailure('Recipe not found');
        when(() => mockRepository.removeFromFavorites(tRecipeId))
            .thenAnswer((_) async => const Left(failure));

        // act
        final result = await useCase(params);

        // assert
        expect(result, const Left(failure));
      });
    });

    group('network error handling', () {
      test('should return NetworkFailure when offline', () async {
        // arrange
        const params = ToggleFavoriteParams(
          recipeId: tRecipeId,
          isFavorite: false,
        );
        const failure = NetworkFailure('No internet connection');
        when(() => mockRepository.addToFavorites(tRecipeId))
            .thenAnswer((_) async => const Left(failure));

        // act
        final result = await useCase(params);

        // assert
        expect(result, const Left(failure));
      });
    });
  });

  group('ToggleFavoriteParams', () {
    test('should be equatable', () {
      // arrange
      const params1 = ToggleFavoriteParams(
        recipeId: 'recipe-1',
        isFavorite: true,
      );
      const params2 = ToggleFavoriteParams(
        recipeId: 'recipe-1',
        isFavorite: true,
      );
      const params3 = ToggleFavoriteParams(
        recipeId: 'recipe-2',
        isFavorite: true,
      );

      // assert
      expect(params1, params2);
      expect(params1, isNot(params3));
    });

    test('should have correct props', () {
      // arrange
      const params = ToggleFavoriteParams(
        recipeId: 'recipe-1',
        isFavorite: true,
      );

      // assert
      expect(params.props, ['recipe-1', true]);
    });
  });
}
