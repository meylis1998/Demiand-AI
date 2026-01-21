import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/recipes/domain/entities/ingredient.dart';
import 'package:demiand_ai/features/recipes/domain/entities/recipe.dart';
import 'package:demiand_ai/features/recipes/domain/repositories/recipe_repository.dart';
import 'package:demiand_ai/features/recipes/domain/usecases/get_recipe_by_id_usecase.dart';
import 'package:demiand_ai/features/recipes/domain/usecases/search_recipes_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockRecipeRepository extends Mock implements RecipeRepository {}

void main() {
  late MockRecipeRepository mockRepository;
  late SearchRecipesUseCase searchRecipesUseCase;
  late GetRecipeByIdUseCase getRecipeByIdUseCase;

  setUp(() {
    mockRepository = MockRecipeRepository();
    searchRecipesUseCase = SearchRecipesUseCase(mockRepository);
    getRecipeByIdUseCase = GetRecipeByIdUseCase(mockRepository);
  });

  const tRecipe = Recipe(
    id: 'recipe-1',
    title: 'Pasta Carbonara',
    description: 'A classic Italian pasta dish',
    ingredients: [
      Ingredient(
          id: 'ing-1', name: 'Pasta', amount: 500, unit: IngredientUnit.gram),
      Ingredient(
          id: 'ing-2', name: 'Eggs', amount: 4, unit: IngredientUnit.piece),
      Ingredient(
          id: 'ing-3',
          name: 'Pancetta',
          amount: 200,
          unit: IngredientUnit.gram),
    ],
    steps: [
      RecipeStep(
        stepNumber: 1,
        instruction: 'Cook the pasta',
        duration: 10,
      ),
      RecipeStep(
        stepNumber: 2,
        instruction: 'Fry the pancetta',
        duration: 5,
      ),
    ],
    prepTime: 15,
    cookTime: 20,
    servings: 4,
    difficulty: RecipeDifficulty.medium,
    category: RecipeCategory.mainCourse,
    cuisine: 'Italian',
    rating: 4.5,
    reviewCount: 100,
  );

  final tRecipes = [
    tRecipe,
    const Recipe(
      id: 'recipe-2',
      title: 'Chicken Stir Fry',
      description: 'Quick and easy stir fry',
      ingredients: [],
      steps: [],
      prepTime: 10,
      cookTime: 15,
      servings: 2,
      difficulty: RecipeDifficulty.easy,
      category: RecipeCategory.mainCourse,
      cuisine: 'Asian',
    ),
  ];

  group('SearchRecipesUseCase', () {
    test('should return list of recipes matching query', () async {
      // arrange
      when(() => mockRepository.searchRecipes('pasta'))
          .thenAnswer((_) async => Right(tRecipes));

      // act
      final result = await searchRecipesUseCase('pasta');

      // assert
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not fail'),
        (recipes) {
          expect(recipes.length, 2);
          expect(recipes[0].title, 'Pasta Carbonara');
        },
      );
      verify(() => mockRepository.searchRecipes('pasta')).called(1);
    });

    test('should return empty list when no matches', () async {
      // arrange
      when(() => mockRepository.searchRecipes('nonexistent'))
          .thenAnswer((_) async => const Right([]));

      // act
      final result = await searchRecipesUseCase('nonexistent');

      // assert
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not fail'),
        (recipes) => expect(recipes, isEmpty),
      );
    });

    test('should return ServerFailure when server error occurs', () async {
      // arrange
      const failure = ServerFailure('Search failed');
      when(() => mockRepository.searchRecipes('pasta'))
          .thenAnswer((_) async => const Left(failure));

      // act
      final result = await searchRecipesUseCase('pasta');

      // assert
      expect(result, const Left(failure));
    });

    test('should return NetworkFailure when offline', () async {
      // arrange
      const failure = NetworkFailure('No internet connection');
      when(() => mockRepository.searchRecipes('pasta'))
          .thenAnswer((_) async => const Left(failure));

      // act
      final result = await searchRecipesUseCase('pasta');

      // assert
      expect(result, const Left(failure));
    });
  });

  group('GetRecipeByIdUseCase', () {
    test('should return recipe when found', () async {
      // arrange
      when(() => mockRepository.getRecipeById('recipe-1'))
          .thenAnswer((_) async => const Right(tRecipe));

      // act
      final result = await getRecipeByIdUseCase('recipe-1');

      // assert
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not fail'),
        (recipe) {
          expect(recipe.id, 'recipe-1');
          expect(recipe.title, 'Pasta Carbonara');
          expect(recipe.difficulty, RecipeDifficulty.medium);
        },
      );
    });

    test('should return NotFoundFailure when recipe not found', () async {
      // arrange
      const failure = NotFoundFailure('Recipe not found');
      when(() => mockRepository.getRecipeById('invalid-id'))
          .thenAnswer((_) async => const Left(failure));

      // act
      final result = await getRecipeByIdUseCase('invalid-id');

      // assert
      expect(result, const Left(failure));
    });

    test('should return recipe with full details', () async {
      // arrange
      when(() => mockRepository.getRecipeById('recipe-1'))
          .thenAnswer((_) async => const Right(tRecipe));

      // act
      final result = await getRecipeByIdUseCase('recipe-1');

      // assert
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not fail'),
        (recipe) {
          expect(recipe.ingredients.length, 3);
          expect(recipe.steps.length, 2);
          expect(recipe.prepTime, 15);
          expect(recipe.cookTime, 20);
          expect(recipe.servings, 4);
          expect(recipe.rating, 4.5);
        },
      );
    });
  });

  group('Recipe', () {
    test('should calculate total time correctly', () {
      // assert
      expect(tRecipe.prepTime + tRecipe.cookTime, 35);
    });

    test('should be equatable', () {
      // arrange
      const recipe1 = Recipe(
        id: 'recipe-1',
        title: 'Test',
        description: 'Test',
        ingredients: [],
        steps: [],
        prepTime: 10,
        cookTime: 20,
        servings: 4,
        difficulty: RecipeDifficulty.easy,
      );
      const recipe2 = Recipe(
        id: 'recipe-1',
        title: 'Test',
        description: 'Test',
        ingredients: [],
        steps: [],
        prepTime: 10,
        cookTime: 20,
        servings: 4,
        difficulty: RecipeDifficulty.easy,
      );
      const recipe3 = Recipe(
        id: 'recipe-2',
        title: 'Different',
        description: 'Different',
        ingredients: [],
        steps: [],
        prepTime: 10,
        cookTime: 20,
        servings: 4,
        difficulty: RecipeDifficulty.easy,
      );

      // assert
      expect(recipe1, recipe2);
      expect(recipe1, isNot(recipe3));
    });
  });

  group('RecipeStep', () {
    test('should create step with duration', () {
      // arrange
      const step = RecipeStep(
        stepNumber: 1,
        instruction: 'Cook the pasta until al dente',
        duration: 10,
      );

      // assert
      expect(step.stepNumber, 1);
      expect(step.instruction, 'Cook the pasta until al dente');
      expect(step.duration, 10);
    });

    test('should create step without duration', () {
      // arrange
      const step = RecipeStep(
        stepNumber: 1,
        instruction: 'Garnish with parsley',
      );

      // assert
      expect(step.duration, isNull);
    });
  });

  group('Ingredient', () {
    test('should create ingredient with amount and unit', () {
      // arrange
      const ingredient = Ingredient(
        id: 'ing-1',
        name: 'Flour',
        amount: 250,
        unit: IngredientUnit.gram,
      );

      // assert
      expect(ingredient.name, 'Flour');
      expect(ingredient.amount, 250);
      expect(ingredient.unit, IngredientUnit.gram);
    });

    test('should format display amount correctly', () {
      // arrange
      const ingredient = Ingredient(
        id: 'ing-1',
        name: 'Flour',
        amount: 250,
        unit: IngredientUnit.gram,
      );

      // assert
      expect(ingredient.displayAmount, '250 g');
    });

    test('should mark optional ingredients', () {
      // arrange
      const ingredient = Ingredient(
        id: 'ing-1',
        name: 'Parsley',
        amount: 1,
        unit: IngredientUnit.tablespoon,
        isOptional: true,
      );

      // assert
      expect(ingredient.isOptional, true);
    });
  });

  group('RecipeFilter', () {
    test('should create filter with multiple options', () {
      // arrange
      const filter = RecipeFilter(
        category: RecipeCategory.dessert,
        difficulty: RecipeDifficulty.easy,
        maxTotalTime: 30,
        minRating: 4.0,
      );

      // assert
      expect(filter.category, RecipeCategory.dessert);
      expect(filter.difficulty, RecipeDifficulty.easy);
      expect(filter.maxTotalTime, 30);
      expect(filter.minRating, 4.0);
    });

    test('should convert to query params', () {
      // arrange
      const filter = RecipeFilter(
        category: RecipeCategory.mainCourse,
        maxPrepTime: 15,
        minRating: 4.0,
      );

      // act
      final params = filter.toQueryParams();

      // assert
      expect(params['category'], 'mainCourse');
      expect(params['max_prep_time'], 15);
      expect(params['min_rating'], 4.0);
    });

    test('should copy with updated fields', () {
      // arrange
      const original = RecipeFilter(
        category: RecipeCategory.dessert,
        maxTotalTime: 30,
      );

      // act
      final updated = original.copyWith(
        difficulty: RecipeDifficulty.medium,
        minRating: 4.5,
      );

      // assert
      expect(updated.category, RecipeCategory.dessert);
      expect(updated.maxTotalTime, 30);
      expect(updated.difficulty, RecipeDifficulty.medium);
      expect(updated.minRating, 4.5);
    });

    test('should handle dietary restrictions and allergens', () {
      // arrange
      const filter = RecipeFilter(
        dietaryRestrictions: ['vegetarian', 'gluten-free'],
        excludeAllergens: ['peanuts', 'dairy'],
      );

      // act
      final params = filter.toQueryParams();

      // assert
      expect(params['dietary_restrictions'], 'vegetarian,gluten-free');
      expect(params['exclude_allergens'], 'peanuts,dairy');
    });
  });

  group('RecipeDifficulty', () {
    test('should have correct values', () {
      expect(RecipeDifficulty.values.length, 4);
      expect(RecipeDifficulty.values, contains(RecipeDifficulty.easy));
      expect(RecipeDifficulty.values, contains(RecipeDifficulty.medium));
      expect(RecipeDifficulty.values, contains(RecipeDifficulty.hard));
      expect(RecipeDifficulty.values, contains(RecipeDifficulty.expert));
    });
  });

  group('RecipeCategory', () {
    test('should have common categories', () {
      expect(RecipeCategory.values, contains(RecipeCategory.breakfast));
      expect(RecipeCategory.values, contains(RecipeCategory.mainCourse));
      expect(RecipeCategory.values, contains(RecipeCategory.dessert));
      expect(RecipeCategory.values, contains(RecipeCategory.soup));
    });
  });

  group('RecipeSort', () {
    test('should have correct sort options', () {
      expect(RecipeSort.values, contains(RecipeSort.newest));
      expect(RecipeSort.values, contains(RecipeSort.rating));
      expect(RecipeSort.values, contains(RecipeSort.popularity));
      expect(RecipeSort.values, contains(RecipeSort.quickest));
    });
  });

  group('IngredientUnit', () {
    test('should have correct abbreviations', () {
      expect(IngredientUnit.gram.abbreviation, 'g');
      expect(IngredientUnit.kilogram.abbreviation, 'kg');
      expect(IngredientUnit.teaspoon.abbreviation, 'tsp');
      expect(IngredientUnit.tablespoon.abbreviation, 'tbsp');
      expect(IngredientUnit.cup.abbreviation, 'cup');
      expect(IngredientUnit.milliliter.abbreviation, 'ml');
    });
  });
}
