import 'package:demiand_ai/core/error/exceptions.dart';
import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/core/network/network_info.dart';
import 'package:demiand_ai/features/recipes/data/datasources/recipe_local_datasource.dart';
import 'package:demiand_ai/features/recipes/data/datasources/recipe_remote_datasource.dart';
import 'package:demiand_ai/features/recipes/data/models/recipe_model.dart';
import 'package:demiand_ai/features/recipes/domain/entities/recipe.dart';
import 'package:demiand_ai/features/recipes/domain/repositories/recipe_repository.dart';
import 'package:demiand_ai/shared/domain/entities/pagination.dart';
import 'package:fpdart/fpdart.dart';

/// Implementation of RecipeRepository
class RecipeRepositoryImpl implements RecipeRepository {
  /// Creates a RecipeRepositoryImpl
  RecipeRepositoryImpl({
    required RecipeRemoteDataSource remoteDataSource,
    required RecipeLocalDataSource localDataSource,
    required NetworkInfo networkInfo,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource,
        _networkInfo = networkInfo;

  final RecipeRemoteDataSource _remoteDataSource;
  final RecipeLocalDataSource _localDataSource;
  final NetworkInfo _networkInfo;

  @override
  Future<Either<Failure, PaginatedResult<Recipe>>> getRecipes({
    int page = 1,
    int pageSize = 20,
    RecipeFilter? filter,
    RecipeSort sort = RecipeSort.newest,
  }) async {
    if (await _networkInfo.isConnected) {
      try {
        final result = await _remoteDataSource.getRecipes(
          page: page,
          pageSize: pageSize,
          filter: filter,
          sort: sort,
        );

        // Apply local favorite status
        final favoriteIds = await _localDataSource.getFavoriteIds();
        final itemsWithFavorites = result.items.map((recipe) {
          if (favoriteIds.contains(recipe.id)) {
            return recipe.copyWith(isFavorite: true) as RecipeModel;
          }
          return recipe;
        }).toList();

        return Right(result.copyWith(items: itemsWithFavorites));
      } on ServerException catch (e) {
        return Left(ServerFailure( e.message));
      }
    } else {
      // Return cached recipes when offline
      try {
        final cachedRecipes = await _localDataSource.getCachedRecipes();
        return Right(
          PaginatedResult<Recipe>(
            items: cachedRecipes,
            currentPage: 1,
            totalPages: 1,
            totalItems: cachedRecipes.length,
            itemsPerPage: cachedRecipes.length,
          ),
        );
      } on CacheException catch (e) {
        return Left(CacheFailure( e.message));
      }
    }
  }

  @override
  Future<Either<Failure, Recipe>> getRecipeById(String id) async {
    if (await _networkInfo.isConnected) {
      try {
        final recipe = await _remoteDataSource.getRecipeById(id);

        // Check local favorite status
        final favoriteIds = await _localDataSource.getFavoriteIds();
        if (favoriteIds.contains(recipe.id)) {
          return Right(recipe.copyWith(isFavorite: true));
        }

        return Right(recipe);
      } on ServerException catch (e) {
        // Try cache on server failure
        return _getFromCacheOrFail(id, e.message);
      }
    } else {
      return _getFromCacheOrFail(id, 'No internet connection');
    }
  }

  Future<Either<Failure, Recipe>> _getFromCacheOrFail(
    String id,
    String fallbackError,
  ) async {
    try {
      final cachedRecipe = await _localDataSource.getCachedRecipeById(id);
      if (cachedRecipe != null) {
        return Right(cachedRecipe);
      }
      return Left(CacheFailure( fallbackError));
    } on CacheException catch (e) {
      return Left(CacheFailure( e.message));
    }
  }

  @override
  Future<Either<Failure, List<Recipe>>> searchRecipes(String query) async {
    if (await _networkInfo.isConnected) {
      try {
        final recipes = await _remoteDataSource.searchRecipes(query);
        return Right(recipes);
      } on ServerException catch (e) {
        return Left(ServerFailure( e.message));
      }
    } else {
      // Offline search in cached recipes
      try {
        final cachedRecipes = await _localDataSource.getCachedRecipes();
        final filtered = cachedRecipes.where((recipe) {
          final lowerQuery = query.toLowerCase();
          return recipe.title.toLowerCase().contains(lowerQuery) ||
              recipe.description.toLowerCase().contains(lowerQuery) ||
              recipe.tags.any((tag) => tag.toLowerCase().contains(lowerQuery));
        }).toList();
        return Right(filtered);
      } on CacheException catch (e) {
        return Left(CacheFailure( e.message));
      }
    }
  }

  @override
  Future<Either<Failure, List<Recipe>>> getRecipesByCategory(
    RecipeCategory category,
  ) async {
    if (await _networkInfo.isConnected) {
      try {
        final recipes = await _remoteDataSource.getRecipesByCategory(category);
        return Right(recipes);
      } on ServerException catch (e) {
        return Left(ServerFailure( e.message));
      }
    } else {
      // Filter cached recipes by category
      try {
        final cachedRecipes = await _localDataSource.getCachedRecipes();
        final filtered =
            cachedRecipes.where((r) => r.category == category).toList();
        return Right(filtered);
      } on CacheException catch (e) {
        return Left(CacheFailure( e.message));
      }
    }
  }

  @override
  Future<Either<Failure, List<Recipe>>> getFavoriteRecipes() async {
    if (await _networkInfo.isConnected) {
      try {
        final recipes = await _remoteDataSource.getFavoriteRecipes();
        return Right(recipes);
      } on ServerException catch (e) {
        return Left(ServerFailure( e.message));
      }
    } else {
      // Get favorites from local cache
      try {
        final favoriteIds = await _localDataSource.getFavoriteIds();
        final cachedRecipes = await _localDataSource.getCachedRecipes();
        final favorites =
            cachedRecipes.where((r) => favoriteIds.contains(r.id)).toList();
        return Right(favorites);
      } on CacheException catch (e) {
        return Left(CacheFailure( e.message));
      }
    }
  }

  @override
  Future<Either<Failure, void>> addToFavorites(String recipeId) async {
    try {
      // Always update local state
      await _localDataSource.addToFavorites(recipeId);

      // Sync with server if online
      if (await _networkInfo.isConnected) {
        try {
          await _remoteDataSource.addToFavorites(recipeId);
        } on ServerException {
          // Ignore server error, local change is sufficient for offline-first
        }
      }

      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure( e.message));
    }
  }

  @override
  Future<Either<Failure, void>> removeFromFavorites(String recipeId) async {
    try {
      // Always update local state
      await _localDataSource.removeFromFavorites(recipeId);

      // Sync with server if online
      if (await _networkInfo.isConnected) {
        try {
          await _remoteDataSource.removeFromFavorites(recipeId);
        } on ServerException {
          // Ignore server error, local change is sufficient for offline-first
        }
      }

      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure( e.message));
    }
  }

  @override
  Future<Either<Failure, List<Recipe>>> getRecentlyViewed() async {
    if (await _networkInfo.isConnected) {
      try {
        final recipes = await _remoteDataSource.getRecentlyViewed();
        return Right(recipes);
      } on ServerException catch (e) {
        return Left(ServerFailure( e.message));
      }
    } else {
      // Get recently viewed from local
      try {
        final recentIds = await _localDataSource.getRecentlyViewedIds();
        final cachedRecipes = await _localDataSource.getCachedRecipes();

        // Preserve order from recentIds
        final recentRecipes = <Recipe>[];
        for (final id in recentIds) {
          final recipe = cachedRecipes.where((r) => r.id == id).firstOrNull;
          if (recipe != null) {
            recentRecipes.add(recipe);
          }
        }

        return Right(recentRecipes);
      } on CacheException catch (e) {
        return Left(CacheFailure( e.message));
      }
    }
  }

  @override
  Future<Either<Failure, void>> recordView(String recipeId) async {
    try {
      // Always update local state
      await _localDataSource.recordView(recipeId);

      // Sync with server if online
      if (await _networkInfo.isConnected) {
        try {
          await _remoteDataSource.recordView(recipeId);
        } on ServerException {
          // Ignore server error
        }
      }

      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure( e.message));
    }
  }

  @override
  Future<Either<Failure, List<Recipe>>> getRecommendations() async {
    if (await _networkInfo.isConnected) {
      try {
        final recipes = await _remoteDataSource.getRecommendations();
        return Right(recipes);
      } on ServerException catch (e) {
        return Left(ServerFailure( e.message));
      }
    } else {
      return const Left(
        NetworkFailure( 'Recommendations require internet connection'),
      );
    }
  }

  @override
  Future<Either<Failure, List<Recipe>>> getTrendingRecipes() async {
    if (await _networkInfo.isConnected) {
      try {
        final recipes = await _remoteDataSource.getTrendingRecipes();
        return Right(recipes);
      } on ServerException catch (e) {
        return Left(ServerFailure( e.message));
      }
    } else {
      return const Left(
        NetworkFailure( 'Trending recipes require internet connection'),
      );
    }
  }

  @override
  Future<Either<Failure, Recipe>> createRecipe(Recipe recipe) async {
    if (await _networkInfo.isConnected) {
      try {
        final recipeModel = RecipeModel.fromEntity(recipe);
        final createdRecipe = await _remoteDataSource.createRecipe(recipeModel);
        return Right(createdRecipe);
      } on ServerException catch (e) {
        return Left(ServerFailure( e.message));
      }
    } else {
      return const Left(
        NetworkFailure( 'Creating recipes requires internet connection'),
      );
    }
  }

  @override
  Future<Either<Failure, Recipe>> updateRecipe(Recipe recipe) async {
    if (await _networkInfo.isConnected) {
      try {
        final recipeModel = RecipeModel.fromEntity(recipe);
        final updatedRecipe = await _remoteDataSource.updateRecipe(recipeModel);

        // Update cache if recipe is cached
        final cachedRecipe =
            await _localDataSource.getCachedRecipeById(recipe.id);
        if (cachedRecipe != null) {
          await _localDataSource.cacheRecipe(updatedRecipe);
        }

        return Right(updatedRecipe);
      } on ServerException catch (e) {
        return Left(ServerFailure( e.message));
      }
    } else {
      return const Left(
        NetworkFailure( 'Updating recipes requires internet connection'),
      );
    }
  }

  @override
  Future<Either<Failure, void>> deleteRecipe(String recipeId) async {
    if (await _networkInfo.isConnected) {
      try {
        await _remoteDataSource.deleteRecipe(recipeId);

        // Remove from cache
        await _localDataSource.uncacheRecipe(recipeId);

        return const Right(null);
      } on ServerException catch (e) {
        return Left(ServerFailure( e.message));
      }
    } else {
      return const Left(
        NetworkFailure( 'Deleting recipes requires internet connection'),
      );
    }
  }

  @override
  Future<Either<Failure, void>> rateRecipe(String recipeId, double rating) async {
    if (await _networkInfo.isConnected) {
      try {
        await _remoteDataSource.rateRecipe(recipeId, rating);
        return const Right(null);
      } on ServerException catch (e) {
        return Left(ServerFailure( e.message));
      }
    } else {
      return const Left(
        NetworkFailure( 'Rating recipes requires internet connection'),
      );
    }
  }

  @override
  Future<Either<Failure, List<Recipe>>> getCachedRecipes() async {
    try {
      final recipes = await _localDataSource.getCachedRecipes();
      return Right(recipes);
    } on CacheException catch (e) {
      return Left(CacheFailure( e.message));
    }
  }

  @override
  Future<Either<Failure, void>> cacheRecipe(Recipe recipe) async {
    try {
      final recipeModel = RecipeModel.fromEntity(recipe);
      await _localDataSource.cacheRecipe(recipeModel);
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure( e.message));
    }
  }

  @override
  Future<Either<Failure, void>> uncacheRecipe(String recipeId) async {
    try {
      await _localDataSource.uncacheRecipe(recipeId);
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure( e.message));
    }
  }
}
