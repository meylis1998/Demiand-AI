import 'package:demiand_ai/features/recipes/domain/entities/recipe.dart';
import 'package:demiand_ai/features/recipes/domain/repositories/recipe_repository.dart';
import 'package:equatable/equatable.dart';

/// Base class for recipe list events
abstract class RecipeListEvent extends Equatable {
  /// Creates a RecipeListEvent
  const RecipeListEvent();

  @override
  List<Object?> get props => [];
}

/// Event to load recipes
class RecipeListLoadRequested extends RecipeListEvent {
  /// Creates a RecipeListLoadRequested event
  const RecipeListLoadRequested({
    this.filter,
    this.sort = RecipeSort.newest,
  });

  /// Optional filter
  final RecipeFilter? filter;

  /// Sort order
  final RecipeSort sort;

  @override
  List<Object?> get props => [filter, sort];
}

/// Event to load more recipes (pagination)
class RecipeListLoadMoreRequested extends RecipeListEvent {
  /// Creates a RecipeListLoadMoreRequested event
  const RecipeListLoadMoreRequested();
}

/// Event to refresh recipes
class RecipeListRefreshRequested extends RecipeListEvent {
  /// Creates a RecipeListRefreshRequested event
  const RecipeListRefreshRequested();
}

/// Event to update filter
class RecipeListFilterChanged extends RecipeListEvent {
  /// Creates a RecipeListFilterChanged event
  const RecipeListFilterChanged(this.filter);

  /// New filter
  final RecipeFilter? filter;

  @override
  List<Object?> get props => [filter];
}

/// Event to update sort
class RecipeListSortChanged extends RecipeListEvent {
  /// Creates a RecipeListSortChanged event
  const RecipeListSortChanged(this.sort);

  /// New sort order
  final RecipeSort sort;

  @override
  List<Object?> get props => [sort];
}

/// Event to toggle favorite on a recipe
class RecipeListFavoriteToggled extends RecipeListEvent {
  /// Creates a RecipeListFavoriteToggled event
  const RecipeListFavoriteToggled(this.recipe);

  /// Recipe to toggle favorite
  final Recipe recipe;

  @override
  List<Object?> get props => [recipe];
}

/// Event to load trending recipes
class RecipeListTrendingRequested extends RecipeListEvent {
  /// Creates a RecipeListTrendingRequested event
  const RecipeListTrendingRequested();
}

/// Event to load recommended recipes
class RecipeListRecommendationsRequested extends RecipeListEvent {
  /// Creates a RecipeListRecommendationsRequested event
  const RecipeListRecommendationsRequested();
}

/// Event to search recipes
class RecipeListSearchRequested extends RecipeListEvent {
  /// Creates a RecipeListSearchRequested event
  const RecipeListSearchRequested(this.query);

  /// Search query
  final String query;

  @override
  List<Object?> get props => [query];
}

/// Event to clear search results
class RecipeListSearchCleared extends RecipeListEvent {
  /// Creates a RecipeListSearchCleared event
  const RecipeListSearchCleared();
}
