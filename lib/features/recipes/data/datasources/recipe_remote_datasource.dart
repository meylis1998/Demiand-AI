import 'package:demiand_ai/core/api/api_client.dart';
import 'package:demiand_ai/core/api/api_endpoints.dart';
import 'package:demiand_ai/core/error/exceptions.dart';
import 'package:demiand_ai/features/recipes/data/models/recipe_model.dart';
import 'package:demiand_ai/features/recipes/domain/entities/recipe.dart';
import 'package:demiand_ai/features/recipes/domain/repositories/recipe_repository.dart';
import 'package:demiand_ai/shared/domain/entities/pagination.dart';

/// Abstract interface for recipe remote data source
abstract class RecipeRemoteDataSource {
  /// Gets paginated recipes
  Future<PaginatedResponse<RecipeModel>> getRecipes({
    int page = 1,
    int pageSize = 20,
    RecipeFilter? filter,
    RecipeSort sort = RecipeSort.newest,
  });

  /// Gets a recipe by ID
  Future<RecipeModel> getRecipeById(String id);

  /// Searches recipes
  Future<List<RecipeModel>> searchRecipes(String query);

  /// Gets recipes by category
  Future<List<RecipeModel>> getRecipesByCategory(RecipeCategory category);

  /// Gets favorite recipes
  Future<List<RecipeModel>> getFavoriteRecipes();

  /// Adds recipe to favorites
  Future<void> addToFavorites(String recipeId);

  /// Removes recipe from favorites
  Future<void> removeFromFavorites(String recipeId);

  /// Gets recently viewed recipes
  Future<List<RecipeModel>> getRecentlyViewed();

  /// Records that a recipe was viewed
  Future<void> recordView(String recipeId);

  /// Gets recipe recommendations
  Future<List<RecipeModel>> getRecommendations();

  /// Gets trending recipes
  Future<List<RecipeModel>> getTrendingRecipes();

  /// Creates a new recipe
  Future<RecipeModel> createRecipe(RecipeModel recipe);

  /// Updates an existing recipe
  Future<RecipeModel> updateRecipe(RecipeModel recipe);

  /// Deletes a recipe
  Future<void> deleteRecipe(String recipeId);

  /// Rates a recipe
  Future<void> rateRecipe(String recipeId, double rating);
}

/// Implementation of RecipeRemoteDataSource
class RecipeRemoteDataSourceImpl implements RecipeRemoteDataSource {
  /// Creates a RecipeRemoteDataSourceImpl
  RecipeRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<PaginatedResponse<RecipeModel>> getRecipes({
    int page = 1,
    int pageSize = 20,
    RecipeFilter? filter,
    RecipeSort sort = RecipeSort.newest,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'page_size': pageSize,
        'sort': sort.name,
        ...?filter?.toQueryParams(),
      };

      final response = await _apiClient.get(
        ApiEndpoints.recipes,
        queryParameters: queryParams,
      );

      final data = response.data as Map<String, dynamic>;
      final items = (data['items'] as List<dynamic>)
          .map((e) => RecipeModel.fromJson(e as Map<String, dynamic>))
          .toList();

      return PaginatedResponse<RecipeModel>(
        items: items,
        currentPage: data['current_page'] as int? ?? page,
        totalPages: data['total_pages'] as int? ?? 1,
        totalItems: data['total_items'] as int? ?? items.length,
        itemsPerPage: data['items_per_page'] as int? ?? pageSize,
      );
    } on ServerException {
      rethrow;
    } on Exception catch (e) {
      throw ServerException( 'Failed to get recipes: $e');
    }
  }

  @override
  Future<RecipeModel> getRecipeById(String id) async {
    try {
      final response = await _apiClient.get('${ApiEndpoints.recipes}/$id');
      return RecipeModel.fromJson(response.data as Map<String, dynamic>);
    } on ServerException {
      rethrow;
    } on Exception catch (e) {
      throw ServerException( 'Failed to get recipe: $e');
    }
  }

  @override
  Future<List<RecipeModel>> searchRecipes(String query) async {
    try {
      final response = await _apiClient.get(
        ApiEndpoints.searchRecipes,
        queryParameters: {'q': query},
      );

      final data = response.data as Map<String, dynamic>;
      final items = data['items'] as List<dynamic>? ?? [];
      return items
          .map((e) => RecipeModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ServerException {
      rethrow;
    } on Exception catch (e) {
      throw ServerException( 'Failed to search recipes: $e');
    }
  }

  @override
  Future<List<RecipeModel>> getRecipesByCategory(RecipeCategory category) async {
    try {
      final response = await _apiClient.get(
        ApiEndpoints.recipesByCategory,
        queryParameters: {'category': category.name},
      );

      final data = response.data as Map<String, dynamic>;
      final items = data['items'] as List<dynamic>? ?? [];
      return items
          .map((e) => RecipeModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ServerException {
      rethrow;
    } on Exception catch (e) {
      throw ServerException( 'Failed to get recipes by category: $e');
    }
  }

  @override
  Future<List<RecipeModel>> getFavoriteRecipes() async {
    try {
      final response = await _apiClient.get(ApiEndpoints.favoriteRecipes);

      final data = response.data as Map<String, dynamic>;
      final items = data['items'] as List<dynamic>? ?? [];
      return items
          .map((e) => RecipeModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ServerException {
      rethrow;
    } on Exception catch (e) {
      throw ServerException( 'Failed to get favorite recipes: $e');
    }
  }

  @override
  Future<void> addToFavorites(String recipeId) async {
    try {
      await _apiClient.post(
        '${ApiEndpoints.recipes}/$recipeId/favorite',
        data: {},
      );
    } on ServerException {
      rethrow;
    } on Exception catch (e) {
      throw ServerException( 'Failed to add to favorites: $e');
    }
  }

  @override
  Future<void> removeFromFavorites(String recipeId) async {
    try {
      await _apiClient.delete('${ApiEndpoints.recipes}/$recipeId/favorite');
    } on ServerException {
      rethrow;
    } on Exception catch (e) {
      throw ServerException( 'Failed to remove from favorites: $e');
    }
  }

  @override
  Future<List<RecipeModel>> getRecentlyViewed() async {
    try {
      final response = await _apiClient.get(ApiEndpoints.recentlyViewedRecipes);

      final data = response.data as Map<String, dynamic>;
      final items = data['items'] as List<dynamic>? ?? [];
      return items
          .map((e) => RecipeModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ServerException {
      rethrow;
    } on Exception catch (e) {
      throw ServerException( 'Failed to get recently viewed: $e');
    }
  }

  @override
  Future<void> recordView(String recipeId) async {
    try {
      await _apiClient.post(
        '${ApiEndpoints.recipes}/$recipeId/view',
        data: {},
      );
    } on ServerException {
      rethrow;
    } on Exception catch (e) {
      throw ServerException( 'Failed to record view: $e');
    }
  }

  @override
  Future<List<RecipeModel>> getRecommendations() async {
    try {
      final response = await _apiClient.get(ApiEndpoints.recommendedRecipes);

      final data = response.data as Map<String, dynamic>;
      final items = data['items'] as List<dynamic>? ?? [];
      return items
          .map((e) => RecipeModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ServerException {
      rethrow;
    } on Exception catch (e) {
      throw ServerException( 'Failed to get recommendations: $e');
    }
  }

  @override
  Future<List<RecipeModel>> getTrendingRecipes() async {
    try {
      final response = await _apiClient.get(ApiEndpoints.trendingRecipes);

      final data = response.data as Map<String, dynamic>;
      final items = data['items'] as List<dynamic>? ?? [];
      return items
          .map((e) => RecipeModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ServerException {
      rethrow;
    } on Exception catch (e) {
      throw ServerException( 'Failed to get trending recipes: $e');
    }
  }

  @override
  Future<RecipeModel> createRecipe(RecipeModel recipe) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.recipes,
        data: recipe.toJson(),
      );
      return RecipeModel.fromJson(response.data as Map<String, dynamic>);
    } on ServerException {
      rethrow;
    } on Exception catch (e) {
      throw ServerException( 'Failed to create recipe: $e');
    }
  }

  @override
  Future<RecipeModel> updateRecipe(RecipeModel recipe) async {
    try {
      final response = await _apiClient.put(
        '${ApiEndpoints.recipes}/${recipe.id}',
        data: recipe.toJson(),
      );
      return RecipeModel.fromJson(response.data as Map<String, dynamic>);
    } on ServerException {
      rethrow;
    } on Exception catch (e) {
      throw ServerException( 'Failed to update recipe: $e');
    }
  }

  @override
  Future<void> deleteRecipe(String recipeId) async {
    try {
      await _apiClient.delete('${ApiEndpoints.recipes}/$recipeId');
    } on ServerException {
      rethrow;
    } on Exception catch (e) {
      throw ServerException( 'Failed to delete recipe: $e');
    }
  }

  @override
  Future<void> rateRecipe(String recipeId, double rating) async {
    try {
      await _apiClient.post(
        '${ApiEndpoints.recipes}/$recipeId/rate',
        data: {'rating': rating},
      );
    } on ServerException {
      rethrow;
    } on Exception catch (e) {
      throw ServerException( 'Failed to rate recipe: $e');
    }
  }
}
