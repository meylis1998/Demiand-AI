import 'package:demiand_ai/features/recipes/domain/entities/recipe.dart';
import 'package:demiand_ai/features/recipes/domain/usecases/get_recipes_usecase.dart';
import 'package:demiand_ai/features/recipes/domain/usecases/get_recommendations_usecase.dart';
import 'package:demiand_ai/features/recipes/domain/usecases/get_trending_recipes_usecase.dart';
import 'package:demiand_ai/features/recipes/domain/usecases/search_recipes_usecase.dart';
import 'package:demiand_ai/features/recipes/domain/usecases/toggle_favorite_usecase.dart';
import 'package:demiand_ai/features/recipes/presentation/bloc/recipe_list_event.dart';
import 'package:demiand_ai/features/recipes/presentation/bloc/recipe_list_state.dart';
import 'package:demiand_ai/shared/domain/usecases/usecase.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// BLoC for managing recipe list
class RecipeListBloc extends Bloc<RecipeListEvent, RecipeListState> {
  /// Creates a RecipeListBloc
  RecipeListBloc({
    required GetRecipesUseCase getRecipesUseCase,
    required GetTrendingRecipesUseCase getTrendingRecipesUseCase,
    required GetRecommendationsUseCase getRecommendationsUseCase,
    required SearchRecipesUseCase searchRecipesUseCase,
    required ToggleFavoriteUseCase toggleFavoriteUseCase,
  })  : _getRecipesUseCase = getRecipesUseCase,
        _getTrendingRecipesUseCase = getTrendingRecipesUseCase,
        _getRecommendationsUseCase = getRecommendationsUseCase,
        _searchRecipesUseCase = searchRecipesUseCase,
        _toggleFavoriteUseCase = toggleFavoriteUseCase,
        super(const RecipeListState.initial()) {
    on<RecipeListLoadRequested>(_onLoadRequested);
    on<RecipeListLoadMoreRequested>(_onLoadMoreRequested);
    on<RecipeListRefreshRequested>(_onRefreshRequested);
    on<RecipeListFilterChanged>(_onFilterChanged);
    on<RecipeListSortChanged>(_onSortChanged);
    on<RecipeListFavoriteToggled>(_onFavoriteToggled);
    on<RecipeListTrendingRequested>(_onTrendingRequested);
    on<RecipeListRecommendationsRequested>(_onRecommendationsRequested);
    on<RecipeListSearchRequested>(_onSearchRequested);
    on<RecipeListSearchCleared>(_onSearchCleared);
  }

  final GetRecipesUseCase _getRecipesUseCase;
  final GetTrendingRecipesUseCase _getTrendingRecipesUseCase;
  final GetRecommendationsUseCase _getRecommendationsUseCase;
  final SearchRecipesUseCase _searchRecipesUseCase;
  final ToggleFavoriteUseCase _toggleFavoriteUseCase;

  static const _pageSize = 20;

  Future<void> _onLoadRequested(
    RecipeListLoadRequested event,
    Emitter<RecipeListState> emit,
  ) async {
    emit(state.copyWith(
      status: RecipeListStatus.loading,
      filter: event.filter,
      sort: event.sort,
      clearError: true,
    ));

    final result = await _getRecipesUseCase(
      GetRecipesParams(
        page: 1,
        pageSize: _pageSize,
        filter: event.filter,
        sort: event.sort,
      ),
    );

    result.fold(
      (failure) => emit(state.copyWith(
        status: RecipeListStatus.error,
        errorMessage: failure.message,
      )),
      (paginatedResult) => emit(state.copyWith(
        status: RecipeListStatus.loaded,
        recipes: paginatedResult.items,
        currentPage: paginatedResult.currentPage,
        totalPages: paginatedResult.totalPages,
        hasReachedMax: !paginatedResult.hasNextPage,
      )),
    );
  }

  Future<void> _onLoadMoreRequested(
    RecipeListLoadMoreRequested event,
    Emitter<RecipeListState> emit,
  ) async {
    if (!state.canLoadMore) return;

    emit(state.copyWith(status: RecipeListStatus.loadingMore));

    final nextPage = state.currentPage + 1;
    final result = await _getRecipesUseCase(
      GetRecipesParams(
        page: nextPage,
        pageSize: _pageSize,
        filter: state.filter,
        sort: state.sort,
      ),
    );

    result.fold(
      (failure) => emit(state.copyWith(
        status: RecipeListStatus.loaded,
        errorMessage: failure.message,
      )),
      (paginatedResult) {
        final newRecipes = List<Recipe>.from(state.recipes)
          ..addAll(paginatedResult.items);
        emit(state.copyWith(
          status: RecipeListStatus.loaded,
          recipes: newRecipes,
          currentPage: paginatedResult.currentPage,
          totalPages: paginatedResult.totalPages,
          hasReachedMax: !paginatedResult.hasNextPage,
        ));
      },
    );
  }

  Future<void> _onRefreshRequested(
    RecipeListRefreshRequested event,
    Emitter<RecipeListState> emit,
  ) async {
    emit(state.copyWith(status: RecipeListStatus.refreshing, clearError: true));

    final result = await _getRecipesUseCase(
      GetRecipesParams(
        page: 1,
        pageSize: _pageSize,
        filter: state.filter,
        sort: state.sort,
      ),
    );

    result.fold(
      (failure) => emit(state.copyWith(
        status: RecipeListStatus.loaded,
        errorMessage: failure.message,
      )),
      (paginatedResult) => emit(state.copyWith(
        status: RecipeListStatus.loaded,
        recipes: paginatedResult.items,
        currentPage: paginatedResult.currentPage,
        totalPages: paginatedResult.totalPages,
        hasReachedMax: !paginatedResult.hasNextPage,
      )),
    );
  }

  Future<void> _onFilterChanged(
    RecipeListFilterChanged event,
    Emitter<RecipeListState> emit,
  ) async {
    add(RecipeListLoadRequested(filter: event.filter, sort: state.sort));
  }

  Future<void> _onSortChanged(
    RecipeListSortChanged event,
    Emitter<RecipeListState> emit,
  ) async {
    add(RecipeListLoadRequested(filter: state.filter, sort: event.sort));
  }

  Future<void> _onFavoriteToggled(
    RecipeListFavoriteToggled event,
    Emitter<RecipeListState> emit,
  ) async {
    final result = await _toggleFavoriteUseCase(
      ToggleFavoriteParams(
        recipeId: event.recipe.id,
        isFavorite: event.recipe.isFavorite,
      ),
    );

    result.fold(
      (failure) => emit(state.copyWith(errorMessage: failure.message)),
      (_) {
        // Update local state
        final updatedRecipes = state.recipes.map((recipe) {
          if (recipe.id == event.recipe.id) {
            return recipe.copyWith(isFavorite: !recipe.isFavorite);
          }
          return recipe;
        }).toList();

        emit(state.copyWith(recipes: updatedRecipes));
      },
    );
  }

  Future<void> _onTrendingRequested(
    RecipeListTrendingRequested event,
    Emitter<RecipeListState> emit,
  ) async {
    final result = await _getTrendingRecipesUseCase(const NoParams());

    result.fold(
      (failure) => {},
      (recipes) => emit(state.copyWith(trendingRecipes: recipes)),
    );
  }

  Future<void> _onRecommendationsRequested(
    RecipeListRecommendationsRequested event,
    Emitter<RecipeListState> emit,
  ) async {
    final result = await _getRecommendationsUseCase(const NoParams());

    result.fold(
      (failure) => {},
      (recipes) => emit(state.copyWith(recommendedRecipes: recipes)),
    );
  }

  Future<void> _onSearchRequested(
    RecipeListSearchRequested event,
    Emitter<RecipeListState> emit,
  ) async {
    if (event.query.trim().isEmpty) {
      add(const RecipeListSearchCleared());
      return;
    }

    emit(state.copyWith(status: RecipeListStatus.loading, clearError: true));

    final result = await _searchRecipesUseCase(event.query);

    result.fold(
      (failure) => emit(state.copyWith(
        status: RecipeListStatus.error,
        errorMessage: failure.message,
      )),
      (recipes) => emit(state.copyWith(
        status: RecipeListStatus.loaded,
        recipes: recipes,
        currentPage: 1,
        totalPages: 1,
        hasReachedMax: true,
      )),
    );
  }

  Future<void> _onSearchCleared(
    RecipeListSearchCleared event,
    Emitter<RecipeListState> emit,
  ) async {
    add(RecipeListLoadRequested(filter: state.filter, sort: state.sort));
  }
}
