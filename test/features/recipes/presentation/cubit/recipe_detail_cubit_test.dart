import 'package:bloc_test/bloc_test.dart';
import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/recipes/domain/entities/ingredient.dart';
import 'package:demiand_ai/features/recipes/domain/entities/recipe.dart';
import 'package:demiand_ai/features/recipes/domain/usecases/cache_recipe_usecase.dart';
import 'package:demiand_ai/features/recipes/domain/usecases/get_recipe_by_id_usecase.dart';
import 'package:demiand_ai/features/recipes/domain/usecases/rate_recipe_usecase.dart';
import 'package:demiand_ai/features/recipes/domain/usecases/record_recipe_view_usecase.dart';
import 'package:demiand_ai/features/recipes/domain/usecases/toggle_favorite_usecase.dart';
import 'package:demiand_ai/features/recipes/domain/usecases/uncache_recipe_usecase.dart';
import 'package:demiand_ai/features/recipes/presentation/cubit/recipe_detail_cubit.dart';
import 'package:demiand_ai/features/recipes/presentation/cubit/recipe_detail_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockGetRecipeByIdUseCase extends Mock implements GetRecipeByIdUseCase {}

class MockToggleFavoriteUseCase extends Mock implements ToggleFavoriteUseCase {}

class MockCacheRecipeUseCase extends Mock implements CacheRecipeUseCase {}

class MockUncacheRecipeUseCase extends Mock implements UncacheRecipeUseCase {}

class MockRateRecipeUseCase extends Mock implements RateRecipeUseCase {}

class MockRecordRecipeViewUseCase extends Mock
    implements RecordRecipeViewUseCase {}

void main() {
  late MockGetRecipeByIdUseCase mockGetRecipeByIdUseCase;
  late MockToggleFavoriteUseCase mockToggleFavoriteUseCase;
  late MockCacheRecipeUseCase mockCacheRecipeUseCase;
  late MockUncacheRecipeUseCase mockUncacheRecipeUseCase;
  late MockRateRecipeUseCase mockRateRecipeUseCase;
  late MockRecordRecipeViewUseCase mockRecordRecipeViewUseCase;

  setUp(() {
    mockGetRecipeByIdUseCase = MockGetRecipeByIdUseCase();
    mockToggleFavoriteUseCase = MockToggleFavoriteUseCase();
    mockCacheRecipeUseCase = MockCacheRecipeUseCase();
    mockUncacheRecipeUseCase = MockUncacheRecipeUseCase();
    mockRateRecipeUseCase = MockRateRecipeUseCase();
    mockRecordRecipeViewUseCase = MockRecordRecipeViewUseCase();
  });

  setUpAll(() {
    registerFallbackValue(const ToggleFavoriteParams(
      recipeId: 'recipe-1',
      isFavorite: false,
    ));
    registerFallbackValue(const RateRecipeParams(
      recipeId: 'recipe-1',
      rating: 5.0,
    ));
    registerFallbackValue(const Recipe(
      id: 'recipe-1',
      title: 'Test Recipe',
      description: 'Test',
      ingredients: [],
      steps: [],
      prepTime: 10,
      cookTime: 20,
      servings: 4,
      difficulty: RecipeDifficulty.easy,
    ));
  });

  RecipeDetailCubit buildCubit() {
    return RecipeDetailCubit(
      getRecipeByIdUseCase: mockGetRecipeByIdUseCase,
      toggleFavoriteUseCase: mockToggleFavoriteUseCase,
      cacheRecipeUseCase: mockCacheRecipeUseCase,
      uncacheRecipeUseCase: mockUncacheRecipeUseCase,
      rateRecipeUseCase: mockRateRecipeUseCase,
      recordRecipeViewUseCase: mockRecordRecipeViewUseCase,
    );
  }

  const tRecipe = Recipe(
    id: 'recipe-1',
    title: 'Pasta Carbonara',
    description: 'Classic Italian pasta',
    ingredients: [
      Ingredient(
        id: 'ing-1',
        name: 'Pasta',
        amount: 500,
        unit: IngredientUnit.gram,
      ),
    ],
    steps: [
      RecipeStep(stepNumber: 1, instruction: 'Cook pasta', duration: 10),
      RecipeStep(stepNumber: 2, instruction: 'Make sauce', duration: 5),
      RecipeStep(stepNumber: 3, instruction: 'Mix together', duration: 2),
    ],
    prepTime: 15,
    cookTime: 20,
    servings: 4,
    difficulty: RecipeDifficulty.medium,
    isFavorite: false,
    rating: 4.5,
  );

  group('RecipeDetailCubit', () {
    test('initial state is correct', () {
      expect(buildCubit().state, const RecipeDetailState.initial());
    });

    group('loadRecipe', () {
      blocTest<RecipeDetailCubit, RecipeDetailState>(
        'emits [loading, loaded] when loadRecipe succeeds',
        build: () {
          when(() => mockGetRecipeByIdUseCase(any()))
              .thenAnswer((_) async => const Right(tRecipe));
          when(() => mockRecordRecipeViewUseCase(any()))
              .thenAnswer((_) async => const Right(null));
          return buildCubit();
        },
        act: (cubit) => cubit.loadRecipe('recipe-1'),
        expect: () => [
          const RecipeDetailState(status: RecipeDetailStatus.loading),
          const RecipeDetailState(
            status: RecipeDetailStatus.loaded,
            recipe: tRecipe,
            currentStepIndex: 0,
          ),
        ],
        verify: (_) {
          verify(() => mockGetRecipeByIdUseCase('recipe-1')).called(1);
          verify(() => mockRecordRecipeViewUseCase('recipe-1')).called(1);
        },
      );

      blocTest<RecipeDetailCubit, RecipeDetailState>(
        'emits [loading, error] when loadRecipe fails',
        build: () {
          when(() => mockGetRecipeByIdUseCase(any())).thenAnswer(
              (_) async => const Left(NotFoundFailure('Recipe not found')));
          return buildCubit();
        },
        act: (cubit) => cubit.loadRecipe('invalid-id'),
        expect: () => [
          const RecipeDetailState(status: RecipeDetailStatus.loading),
          const RecipeDetailState(
            status: RecipeDetailStatus.error,
            errorMessage: 'Recipe not found',
          ),
        ],
      );
    });

    group('toggleFavorite', () {
      blocTest<RecipeDetailCubit, RecipeDetailState>(
        'emits state with toggled favorite when successful',
        build: () {
          when(() => mockToggleFavoriteUseCase(any()))
              .thenAnswer((_) async => const Right(null));
          return buildCubit();
        },
        seed: () => const RecipeDetailState(
          status: RecipeDetailStatus.loaded,
          recipe: tRecipe,
        ),
        act: (cubit) => cubit.toggleFavorite(),
        expect: () => [
          RecipeDetailState(
            status: RecipeDetailStatus.loaded,
            recipe: tRecipe.copyWith(isFavorite: true),
          ),
        ],
      );

      blocTest<RecipeDetailCubit, RecipeDetailState>(
        'emits error when toggleFavorite fails',
        build: () {
          when(() => mockToggleFavoriteUseCase(any())).thenAnswer(
              (_) async => const Left(ServerFailure('Server error')));
          return buildCubit();
        },
        seed: () => const RecipeDetailState(
          status: RecipeDetailStatus.loaded,
          recipe: tRecipe,
        ),
        act: (cubit) => cubit.toggleFavorite(),
        expect: () => [
          const RecipeDetailState(
            status: RecipeDetailStatus.loaded,
            recipe: tRecipe,
            errorMessage: 'Server error',
          ),
        ],
      );

      blocTest<RecipeDetailCubit, RecipeDetailState>(
        'does nothing when recipe is null',
        build: () => buildCubit(),
        act: (cubit) => cubit.toggleFavorite(),
        expect: () => [],
      );
    });

    group('cacheRecipe', () {
      blocTest<RecipeDetailCubit, RecipeDetailState>(
        'emits [caching, loaded with isCached true] when successful',
        build: () {
          when(() => mockCacheRecipeUseCase(any()))
              .thenAnswer((_) async => const Right(null));
          return buildCubit();
        },
        seed: () => const RecipeDetailState(
          status: RecipeDetailStatus.loaded,
          recipe: tRecipe,
        ),
        act: (cubit) => cubit.cacheRecipe(),
        expect: () => [
          const RecipeDetailState(
            status: RecipeDetailStatus.caching,
            recipe: tRecipe,
          ),
          const RecipeDetailState(
            status: RecipeDetailStatus.loaded,
            recipe: tRecipe,
            isCached: true,
          ),
        ],
      );

      blocTest<RecipeDetailCubit, RecipeDetailState>(
        'emits error when cacheRecipe fails',
        build: () {
          when(() => mockCacheRecipeUseCase(any())).thenAnswer(
              (_) async => const Left(CacheFailure('Cache failed')));
          return buildCubit();
        },
        seed: () => const RecipeDetailState(
          status: RecipeDetailStatus.loaded,
          recipe: tRecipe,
        ),
        act: (cubit) => cubit.cacheRecipe(),
        expect: () => [
          const RecipeDetailState(
            status: RecipeDetailStatus.caching,
            recipe: tRecipe,
          ),
          const RecipeDetailState(
            status: RecipeDetailStatus.loaded,
            recipe: tRecipe,
            errorMessage: 'Cache failed',
          ),
        ],
      );
    });

    group('uncacheRecipe', () {
      blocTest<RecipeDetailCubit, RecipeDetailState>(
        'emits state with isCached false when successful',
        build: () {
          when(() => mockUncacheRecipeUseCase(any()))
              .thenAnswer((_) async => const Right(null));
          return buildCubit();
        },
        seed: () => const RecipeDetailState(
          status: RecipeDetailStatus.loaded,
          recipe: tRecipe,
          isCached: true,
        ),
        act: (cubit) => cubit.uncacheRecipe(),
        expect: () => [
          const RecipeDetailState(
            status: RecipeDetailStatus.loaded,
            recipe: tRecipe,
            isCached: false,
          ),
        ],
      );
    });

    group('rateRecipe', () {
      blocTest<RecipeDetailCubit, RecipeDetailState>(
        'emits [rating, loaded with updated rating] when successful',
        build: () {
          when(() => mockRateRecipeUseCase(any()))
              .thenAnswer((_) async => const Right(null));
          return buildCubit();
        },
        seed: () => const RecipeDetailState(
          status: RecipeDetailStatus.loaded,
          recipe: tRecipe,
        ),
        act: (cubit) => cubit.rateRecipe(5.0),
        expect: () => [
          const RecipeDetailState(
            status: RecipeDetailStatus.rating,
            recipe: tRecipe,
          ),
          RecipeDetailState(
            status: RecipeDetailStatus.loaded,
            recipe: tRecipe.copyWith(rating: 5.0),
          ),
        ],
      );

      blocTest<RecipeDetailCubit, RecipeDetailState>(
        'emits error when rateRecipe fails',
        build: () {
          when(() => mockRateRecipeUseCase(any())).thenAnswer(
              (_) async => const Left(ServerFailure('Rating failed')));
          return buildCubit();
        },
        seed: () => const RecipeDetailState(
          status: RecipeDetailStatus.loaded,
          recipe: tRecipe,
        ),
        act: (cubit) => cubit.rateRecipe(5.0),
        expect: () => [
          const RecipeDetailState(
            status: RecipeDetailStatus.rating,
            recipe: tRecipe,
          ),
          const RecipeDetailState(
            status: RecipeDetailStatus.loaded,
            recipe: tRecipe,
            errorMessage: 'Rating failed',
          ),
        ],
      );
    });

    group('cooking mode navigation', () {
      blocTest<RecipeDetailCubit, RecipeDetailState>(
        'startCookingMode resets to first step',
        build: () => buildCubit(),
        seed: () => const RecipeDetailState(
          status: RecipeDetailStatus.loaded,
          recipe: tRecipe,
          currentStepIndex: 2,
        ),
        act: (cubit) => cubit.startCookingMode(),
        expect: () => [
          const RecipeDetailState(
            status: RecipeDetailStatus.loaded,
            recipe: tRecipe,
            currentStepIndex: 0,
          ),
        ],
      );

      blocTest<RecipeDetailCubit, RecipeDetailState>(
        'nextStep increments current step index',
        build: () => buildCubit(),
        seed: () => const RecipeDetailState(
          status: RecipeDetailStatus.loaded,
          recipe: tRecipe,
          currentStepIndex: 0,
        ),
        act: (cubit) => cubit.nextStep(),
        expect: () => [
          const RecipeDetailState(
            status: RecipeDetailStatus.loaded,
            recipe: tRecipe,
            currentStepIndex: 1,
          ),
        ],
      );

      blocTest<RecipeDetailCubit, RecipeDetailState>(
        'nextStep does nothing on last step',
        build: () => buildCubit(),
        seed: () => const RecipeDetailState(
          status: RecipeDetailStatus.loaded,
          recipe: tRecipe,
          currentStepIndex: 2, // Last step (3 steps total)
        ),
        act: (cubit) => cubit.nextStep(),
        expect: () => [],
      );

      blocTest<RecipeDetailCubit, RecipeDetailState>(
        'previousStep decrements current step index',
        build: () => buildCubit(),
        seed: () => const RecipeDetailState(
          status: RecipeDetailStatus.loaded,
          recipe: tRecipe,
          currentStepIndex: 2,
        ),
        act: (cubit) => cubit.previousStep(),
        expect: () => [
          const RecipeDetailState(
            status: RecipeDetailStatus.loaded,
            recipe: tRecipe,
            currentStepIndex: 1,
          ),
        ],
      );

      blocTest<RecipeDetailCubit, RecipeDetailState>(
        'previousStep does nothing on first step',
        build: () => buildCubit(),
        seed: () => const RecipeDetailState(
          status: RecipeDetailStatus.loaded,
          recipe: tRecipe,
          currentStepIndex: 0,
        ),
        act: (cubit) => cubit.previousStep(),
        expect: () => [],
      );

      blocTest<RecipeDetailCubit, RecipeDetailState>(
        'goToStep navigates to specific step',
        build: () => buildCubit(),
        seed: () => const RecipeDetailState(
          status: RecipeDetailStatus.loaded,
          recipe: tRecipe,
          currentStepIndex: 0,
        ),
        act: (cubit) => cubit.goToStep(2),
        expect: () => [
          const RecipeDetailState(
            status: RecipeDetailStatus.loaded,
            recipe: tRecipe,
            currentStepIndex: 2,
          ),
        ],
      );

      blocTest<RecipeDetailCubit, RecipeDetailState>(
        'goToStep ignores invalid index',
        build: () => buildCubit(),
        seed: () => const RecipeDetailState(
          status: RecipeDetailStatus.loaded,
          recipe: tRecipe,
          currentStepIndex: 0,
        ),
        act: (cubit) => cubit.goToStep(10),
        expect: () => [],
      );
    });

    group('clearError', () {
      blocTest<RecipeDetailCubit, RecipeDetailState>(
        'clears error message',
        build: () => buildCubit(),
        seed: () => const RecipeDetailState(
          status: RecipeDetailStatus.loaded,
          recipe: tRecipe,
          errorMessage: 'Some error',
        ),
        act: (cubit) => cubit.clearError(),
        expect: () => [
          const RecipeDetailState(
            status: RecipeDetailStatus.loaded,
            recipe: tRecipe,
          ),
        ],
      );
    });
  });

  group('RecipeDetailState', () {
    test('initial state has correct properties', () {
      const state = RecipeDetailState.initial();
      expect(state.status, RecipeDetailStatus.initial);
      expect(state.recipe, isNull);
      expect(state.errorMessage, isNull);
      expect(state.isCached, false);
      expect(state.currentStepIndex, 0);
    });

    test('isLoading returns true when loading', () {
      const state = RecipeDetailState(status: RecipeDetailStatus.loading);
      expect(state.isLoading, true);
    });

    test('isLoaded returns true when loaded with recipe', () {
      const state = RecipeDetailState(
        status: RecipeDetailStatus.loaded,
        recipe: tRecipe,
      );
      expect(state.isLoaded, true);
    });

    test('currentStep returns correct step', () {
      const state = RecipeDetailState(
        status: RecipeDetailStatus.loaded,
        recipe: tRecipe,
        currentStepIndex: 1,
      );
      expect(state.currentStep?.stepNumber, 2);
      expect(state.currentStep?.instruction, 'Make sauce');
    });

    test('hasNextStep returns correct value', () {
      const state = RecipeDetailState(
        status: RecipeDetailStatus.loaded,
        recipe: tRecipe,
        currentStepIndex: 1,
      );
      expect(state.hasNextStep, true);

      const lastStepState = RecipeDetailState(
        status: RecipeDetailStatus.loaded,
        recipe: tRecipe,
        currentStepIndex: 2,
      );
      expect(lastStepState.hasNextStep, false);
    });

    test('hasPreviousStep returns correct value', () {
      const state = RecipeDetailState(
        status: RecipeDetailStatus.loaded,
        recipe: tRecipe,
        currentStepIndex: 1,
      );
      expect(state.hasPreviousStep, true);

      const firstStepState = RecipeDetailState(
        status: RecipeDetailStatus.loaded,
        recipe: tRecipe,
        currentStepIndex: 0,
      );
      expect(firstStepState.hasPreviousStep, false);
    });

    test('cookingProgress calculates correctly', () {
      const state = RecipeDetailState(
        status: RecipeDetailStatus.loaded,
        recipe: tRecipe,
        currentStepIndex: 0,
      );
      expect(state.cookingProgress, closeTo(0.333, 0.01));

      const middleState = RecipeDetailState(
        status: RecipeDetailStatus.loaded,
        recipe: tRecipe,
        currentStepIndex: 1,
      );
      expect(middleState.cookingProgress, closeTo(0.666, 0.01));

      const lastState = RecipeDetailState(
        status: RecipeDetailStatus.loaded,
        recipe: tRecipe,
        currentStepIndex: 2,
      );
      expect(lastState.cookingProgress, 1.0);
    });

    test('supports value equality', () {
      const state1 = RecipeDetailState(
        status: RecipeDetailStatus.loaded,
        recipe: tRecipe,
      );
      const state2 = RecipeDetailState(
        status: RecipeDetailStatus.loaded,
        recipe: tRecipe,
      );
      expect(state1, state2);
    });
  });
}
