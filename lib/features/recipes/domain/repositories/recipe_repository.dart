import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/recipes/domain/entities/recipe.dart';
import 'package:demiand_ai/shared/domain/entities/pagination.dart';
import 'package:fpdart/fpdart.dart';

/// Repository interface for recipe operations
abstract class RecipeRepository {
  /// Gets paginated list of recipes
  Future<Either<Failure, PaginatedResult<Recipe>>> getRecipes({
    int page = 1,
    int pageSize = 20,
    RecipeFilter? filter,
    RecipeSort sort = RecipeSort.newest,
  });

  /// Gets a recipe by ID
  Future<Either<Failure, Recipe>> getRecipeById(String id);

  /// Searches recipes by query
  Future<Either<Failure, List<Recipe>>> searchRecipes(String query);

  /// Gets recipes by category
  Future<Either<Failure, List<Recipe>>> getRecipesByCategory(
    RecipeCategory category,
  );

  /// Gets user's favorite recipes
  Future<Either<Failure, List<Recipe>>> getFavoriteRecipes();

  /// Adds recipe to favorites
  Future<Either<Failure, void>> addToFavorites(String recipeId);

  /// Removes recipe from favorites
  Future<Either<Failure, void>> removeFromFavorites(String recipeId);

  /// Gets recently viewed recipes
  Future<Either<Failure, List<Recipe>>> getRecentlyViewed();

  /// Records that a recipe was viewed
  Future<Either<Failure, void>> recordView(String recipeId);

  /// Gets recipe recommendations
  Future<Either<Failure, List<Recipe>>> getRecommendations();

  /// Gets trending recipes
  Future<Either<Failure, List<Recipe>>> getTrendingRecipes();

  /// Creates a new recipe
  Future<Either<Failure, Recipe>> createRecipe(Recipe recipe);

  /// Updates an existing recipe
  Future<Either<Failure, Recipe>> updateRecipe(Recipe recipe);

  /// Deletes a recipe
  Future<Either<Failure, void>> deleteRecipe(String recipeId);

  /// Rates a recipe
  Future<Either<Failure, void>> rateRecipe(String recipeId, double rating);

  /// Gets cached recipes for offline access
  Future<Either<Failure, List<Recipe>>> getCachedRecipes();

  /// Caches a recipe for offline access
  Future<Either<Failure, void>> cacheRecipe(Recipe recipe);

  /// Removes a recipe from cache
  Future<Either<Failure, void>> uncacheRecipe(String recipeId);
}

/// Filter options for recipes
class RecipeFilter {
  /// Creates a RecipeFilter
  const RecipeFilter({
    this.category,
    this.cuisine,
    this.difficulty,
    this.maxPrepTime,
    this.maxCookTime,
    this.maxTotalTime,
    this.minRating,
    this.dietaryRestrictions,
    this.excludeAllergens,
    this.ingredients,
    this.excludeIngredients,
  });

  /// Filter by category
  final RecipeCategory? category;

  /// Filter by cuisine
  final String? cuisine;

  /// Filter by difficulty
  final RecipeDifficulty? difficulty;

  /// Maximum prep time in minutes
  final int? maxPrepTime;

  /// Maximum cook time in minutes
  final int? maxCookTime;

  /// Maximum total time in minutes
  final int? maxTotalTime;

  /// Minimum rating
  final double? minRating;

  /// Dietary restrictions to filter for
  final List<String>? dietaryRestrictions;

  /// Allergens to exclude
  final List<String>? excludeAllergens;

  /// Required ingredients
  final List<String>? ingredients;

  /// Ingredients to exclude
  final List<String>? excludeIngredients;

  /// Creates a copy with updated fields
  RecipeFilter copyWith({
    RecipeCategory? category,
    String? cuisine,
    RecipeDifficulty? difficulty,
    int? maxPrepTime,
    int? maxCookTime,
    int? maxTotalTime,
    double? minRating,
    List<String>? dietaryRestrictions,
    List<String>? excludeAllergens,
    List<String>? ingredients,
    List<String>? excludeIngredients,
  }) {
    return RecipeFilter(
      category: category ?? this.category,
      cuisine: cuisine ?? this.cuisine,
      difficulty: difficulty ?? this.difficulty,
      maxPrepTime: maxPrepTime ?? this.maxPrepTime,
      maxCookTime: maxCookTime ?? this.maxCookTime,
      maxTotalTime: maxTotalTime ?? this.maxTotalTime,
      minRating: minRating ?? this.minRating,
      dietaryRestrictions: dietaryRestrictions ?? this.dietaryRestrictions,
      excludeAllergens: excludeAllergens ?? this.excludeAllergens,
      ingredients: ingredients ?? this.ingredients,
      excludeIngredients: excludeIngredients ?? this.excludeIngredients,
    );
  }

  /// Converts to query parameters
  Map<String, dynamic> toQueryParams() {
    return {
      if (category != null) 'category': category!.name,
      if (cuisine != null) 'cuisine': cuisine,
      if (difficulty != null) 'difficulty': difficulty!.name,
      if (maxPrepTime != null) 'max_prep_time': maxPrepTime,
      if (maxCookTime != null) 'max_cook_time': maxCookTime,
      if (maxTotalTime != null) 'max_total_time': maxTotalTime,
      if (minRating != null) 'min_rating': minRating,
      if (dietaryRestrictions != null)
        'dietary_restrictions': dietaryRestrictions!.join(','),
      if (excludeAllergens != null)
        'exclude_allergens': excludeAllergens!.join(','),
      if (ingredients != null) 'ingredients': ingredients!.join(','),
      if (excludeIngredients != null)
        'exclude_ingredients': excludeIngredients!.join(','),
    };
  }
}

/// Sort options for recipes
enum RecipeSort {
  /// Most recent first
  newest,

  /// Oldest first
  oldest,

  /// Highest rated first
  rating,

  /// Most popular first
  popularity,

  /// Shortest time first
  quickest,

  /// Alphabetical
  alphabetical,
}
