import 'package:demiand_ai/features/recipes/domain/entities/recipe.dart';
import 'package:demiand_ai/features/recipes/domain/repositories/recipe_repository.dart';
import 'package:equatable/equatable.dart';

/// Status for recipe list operations
enum RecipeListStatus {
  /// Initial state
  initial,

  /// Loading recipes
  loading,

  /// Loading more recipes (pagination)
  loadingMore,

  /// Recipes loaded successfully
  loaded,

  /// Refreshing recipes
  refreshing,

  /// Error occurred
  error,
}

/// State for recipe list
class RecipeListState extends Equatable {
  /// Creates a RecipeListState
  const RecipeListState({
    this.status = RecipeListStatus.initial,
    this.recipes = const [],
    this.currentPage = 1,
    this.totalPages = 1,
    this.hasReachedMax = false,
    this.filter,
    this.sort = RecipeSort.newest,
    this.errorMessage,
    this.trendingRecipes = const [],
    this.recommendedRecipes = const [],
  });

  /// Initial state
  const RecipeListState.initial() : this();

  /// Current status
  final RecipeListStatus status;

  /// List of recipes
  final List<Recipe> recipes;

  /// Current page number
  final int currentPage;

  /// Total pages available
  final int totalPages;

  /// Whether all pages have been loaded
  final bool hasReachedMax;

  /// Current filter
  final RecipeFilter? filter;

  /// Current sort order
  final RecipeSort sort;

  /// Error message if any
  final String? errorMessage;

  /// Trending recipes
  final List<Recipe> trendingRecipes;

  /// Recommended recipes
  final List<Recipe> recommendedRecipes;

  /// Whether currently loading
  bool get isLoading =>
      status == RecipeListStatus.loading ||
      status == RecipeListStatus.loadingMore;

  /// Whether more recipes can be loaded
  bool get canLoadMore =>
      !hasReachedMax &&
      status != RecipeListStatus.loading &&
      status != RecipeListStatus.loadingMore;

  /// Creates a copy with updated fields
  RecipeListState copyWith({
    RecipeListStatus? status,
    List<Recipe>? recipes,
    int? currentPage,
    int? totalPages,
    bool? hasReachedMax,
    RecipeFilter? filter,
    RecipeSort? sort,
    String? errorMessage,
    List<Recipe>? trendingRecipes,
    List<Recipe>? recommendedRecipes,
    bool clearError = false,
    bool clearFilter = false,
  }) {
    return RecipeListState(
      status: status ?? this.status,
      recipes: recipes ?? this.recipes,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      filter: clearFilter ? null : (filter ?? this.filter),
      sort: sort ?? this.sort,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      trendingRecipes: trendingRecipes ?? this.trendingRecipes,
      recommendedRecipes: recommendedRecipes ?? this.recommendedRecipes,
    );
  }

  @override
  List<Object?> get props => [
        status,
        recipes,
        currentPage,
        totalPages,
        hasReachedMax,
        filter,
        sort,
        errorMessage,
        trendingRecipes,
        recommendedRecipes,
      ];
}
