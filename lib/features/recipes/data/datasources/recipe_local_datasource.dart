import 'dart:convert';

import 'package:demiand_ai/core/error/exceptions.dart';
import 'package:demiand_ai/features/recipes/data/models/recipe_model.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Abstract interface for recipe local data source
abstract class RecipeLocalDataSource {
  /// Gets cached recipes
  Future<List<RecipeModel>> getCachedRecipes();

  /// Caches a recipe
  Future<void> cacheRecipe(RecipeModel recipe);

  /// Removes a recipe from cache
  Future<void> uncacheRecipe(String recipeId);

  /// Gets a cached recipe by ID
  Future<RecipeModel?> getCachedRecipeById(String id);

  /// Gets favorite recipe IDs
  Future<List<String>> getFavoriteIds();

  /// Adds a recipe to favorites
  Future<void> addToFavorites(String recipeId);

  /// Removes a recipe from favorites
  Future<void> removeFromFavorites(String recipeId);

  /// Gets recently viewed recipe IDs
  Future<List<String>> getRecentlyViewedIds();

  /// Records a recipe view
  Future<void> recordView(String recipeId);

  /// Clears all cached recipes
  Future<void> clearCache();
}

/// Implementation of RecipeLocalDataSource
class RecipeLocalDataSourceImpl implements RecipeLocalDataSource {
  /// Creates a RecipeLocalDataSourceImpl
  RecipeLocalDataSourceImpl();

  static const String _boxName = 'recipes_cache';
  static const String _cachedRecipesKey = 'cached_recipes';
  static const String _favoriteIdsKey = 'recipe_favorite_ids';
  static const String _recentlyViewedKey = 'recipe_recently_viewed';
  static const int _maxRecentlyViewed = 20;

  Future<Box<String>> _openBox() async {
    return Hive.openBox<String>(_boxName);
  }

  @override
  Future<List<RecipeModel>> getCachedRecipes() async {
    try {
      final box = await _openBox();
      final cached = box.get(_cachedRecipesKey);
      if (cached == null) {
        return [];
      }

      final List<dynamic> jsonList = jsonDecode(cached) as List<dynamic>;
      return jsonList
          .map((e) => RecipeModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on Exception catch (e) {
      throw CacheException('Failed to get cached recipes: $e');
    }
  }

  @override
  Future<void> cacheRecipe(RecipeModel recipe) async {
    try {
      final cachedRecipes = await getCachedRecipes();

      // Check if recipe already exists
      final existingIndex = cachedRecipes.indexWhere((r) => r.id == recipe.id);
      if (existingIndex != -1) {
        cachedRecipes[existingIndex] = recipe;
      } else {
        cachedRecipes.add(recipe);
      }

      final jsonList = cachedRecipes.map((r) => r.toJson()).toList();
      final box = await _openBox();
      await box.put(_cachedRecipesKey, jsonEncode(jsonList));
    } on Exception catch (e) {
      throw CacheException('Failed to cache recipe: $e');
    }
  }

  @override
  Future<void> uncacheRecipe(String recipeId) async {
    try {
      final cachedRecipes = await getCachedRecipes();
      cachedRecipes.removeWhere((r) => r.id == recipeId);

      final jsonList = cachedRecipes.map((r) => r.toJson()).toList();
      final box = await _openBox();
      await box.put(_cachedRecipesKey, jsonEncode(jsonList));
    } on Exception catch (e) {
      throw CacheException('Failed to uncache recipe: $e');
    }
  }

  @override
  Future<RecipeModel?> getCachedRecipeById(String id) async {
    try {
      final cachedRecipes = await getCachedRecipes();
      return cachedRecipes.where((r) => r.id == id).firstOrNull;
    } on Exception catch (e) {
      throw CacheException('Failed to get cached recipe: $e');
    }
  }

  @override
  Future<List<String>> getFavoriteIds() async {
    try {
      final box = await _openBox();
      final cached = box.get(_favoriteIdsKey);
      if (cached == null) {
        return [];
      }

      final List<dynamic> jsonList = jsonDecode(cached) as List<dynamic>;
      return jsonList.cast<String>();
    } on Exception catch (e) {
      throw CacheException('Failed to get favorite IDs: $e');
    }
  }

  @override
  Future<void> addToFavorites(String recipeId) async {
    try {
      final favoriteIds = await getFavoriteIds();
      if (!favoriteIds.contains(recipeId)) {
        favoriteIds.add(recipeId);
        final box = await _openBox();
        await box.put(_favoriteIdsKey, jsonEncode(favoriteIds));
      }
    } on Exception catch (e) {
      throw CacheException('Failed to add to favorites: $e');
    }
  }

  @override
  Future<void> removeFromFavorites(String recipeId) async {
    try {
      final favoriteIds = await getFavoriteIds();
      favoriteIds.remove(recipeId);
      final box = await _openBox();
      await box.put(_favoriteIdsKey, jsonEncode(favoriteIds));
    } on Exception catch (e) {
      throw CacheException('Failed to remove from favorites: $e');
    }
  }

  @override
  Future<List<String>> getRecentlyViewedIds() async {
    try {
      final box = await _openBox();
      final cached = box.get(_recentlyViewedKey);
      if (cached == null) {
        return [];
      }

      final List<dynamic> jsonList = jsonDecode(cached) as List<dynamic>;
      return jsonList.cast<String>();
    } on Exception catch (e) {
      throw CacheException('Failed to get recently viewed: $e');
    }
  }

  @override
  Future<void> recordView(String recipeId) async {
    try {
      final recentlyViewed = await getRecentlyViewedIds();

      // Remove if already exists (to move to front)
      recentlyViewed.remove(recipeId);

      // Add to front
      recentlyViewed.insert(0, recipeId);

      // Keep only max items
      final trimmed = recentlyViewed.take(_maxRecentlyViewed).toList();

      final box = await _openBox();
      await box.put(_recentlyViewedKey, jsonEncode(trimmed));
    } on Exception catch (e) {
      throw CacheException('Failed to record view: $e');
    }
  }

  @override
  Future<void> clearCache() async {
    try {
      final box = await _openBox();
      await box.delete(_cachedRecipesKey);
      await box.delete(_favoriteIdsKey);
      await box.delete(_recentlyViewedKey);
    } on Exception catch (e) {
      throw CacheException('Failed to clear cache: $e');
    }
  }
}
