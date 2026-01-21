import 'package:demiand_ai/features/recipes/domain/usecases/cache_recipe_usecase.dart';
import 'package:demiand_ai/features/recipes/domain/usecases/get_recipe_by_id_usecase.dart';
import 'package:demiand_ai/features/recipes/domain/usecases/rate_recipe_usecase.dart';
import 'package:demiand_ai/features/recipes/domain/usecases/record_recipe_view_usecase.dart';
import 'package:demiand_ai/features/recipes/domain/usecases/toggle_favorite_usecase.dart';
import 'package:demiand_ai/features/recipes/domain/usecases/uncache_recipe_usecase.dart';
import 'package:demiand_ai/features/recipes/presentation/cubit/recipe_detail_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Cubit for managing recipe detail state
class RecipeDetailCubit extends Cubit<RecipeDetailState> {
  /// Creates a RecipeDetailCubit
  RecipeDetailCubit({
    required GetRecipeByIdUseCase getRecipeByIdUseCase,
    required ToggleFavoriteUseCase toggleFavoriteUseCase,
    required CacheRecipeUseCase cacheRecipeUseCase,
    required UncacheRecipeUseCase uncacheRecipeUseCase,
    required RateRecipeUseCase rateRecipeUseCase,
    required RecordRecipeViewUseCase recordRecipeViewUseCase,
  })  : _getRecipeByIdUseCase = getRecipeByIdUseCase,
        _toggleFavoriteUseCase = toggleFavoriteUseCase,
        _cacheRecipeUseCase = cacheRecipeUseCase,
        _uncacheRecipeUseCase = uncacheRecipeUseCase,
        _rateRecipeUseCase = rateRecipeUseCase,
        _recordRecipeViewUseCase = recordRecipeViewUseCase,
        super(const RecipeDetailState.initial());

  final GetRecipeByIdUseCase _getRecipeByIdUseCase;
  final ToggleFavoriteUseCase _toggleFavoriteUseCase;
  final CacheRecipeUseCase _cacheRecipeUseCase;
  final UncacheRecipeUseCase _uncacheRecipeUseCase;
  final RateRecipeUseCase _rateRecipeUseCase;
  final RecordRecipeViewUseCase _recordRecipeViewUseCase;

  /// Loads a recipe by ID
  Future<void> loadRecipe(String recipeId) async {
    emit(state.copyWith(status: RecipeDetailStatus.loading, clearError: true));

    final result = await _getRecipeByIdUseCase(recipeId);

    await result.fold(
      (failure) async => emit(state.copyWith(
        status: RecipeDetailStatus.error,
        errorMessage: failure.message,
      )),
      (recipe) async {
        emit(state.copyWith(
          status: RecipeDetailStatus.loaded,
          recipe: recipe,
          currentStepIndex: 0,
        ));

        // Record the view
        await _recordRecipeViewUseCase(recipeId);
      },
    );
  }

  /// Toggles favorite status
  Future<void> toggleFavorite() async {
    if (state.recipe == null) return;

    final result = await _toggleFavoriteUseCase(
      ToggleFavoriteParams(
        recipeId: state.recipe!.id,
        isFavorite: state.recipe!.isFavorite,
      ),
    );

    result.fold(
      (failure) => emit(state.copyWith(errorMessage: failure.message)),
      (_) {
        final updatedRecipe = state.recipe!.copyWith(
          isFavorite: !state.recipe!.isFavorite,
        );
        emit(state.copyWith(recipe: updatedRecipe));
      },
    );
  }

  /// Caches the recipe for offline access
  Future<void> cacheRecipe() async {
    if (state.recipe == null) return;

    emit(state.copyWith(status: RecipeDetailStatus.caching));

    final result = await _cacheRecipeUseCase(state.recipe!);

    result.fold(
      (failure) => emit(state.copyWith(
        status: RecipeDetailStatus.loaded,
        errorMessage: failure.message,
      )),
      (_) => emit(state.copyWith(
        status: RecipeDetailStatus.loaded,
        isCached: true,
      )),
    );
  }

  /// Removes the recipe from cache
  Future<void> uncacheRecipe() async {
    if (state.recipe == null) return;

    final result = await _uncacheRecipeUseCase(state.recipe!.id);

    result.fold(
      (failure) => emit(state.copyWith(errorMessage: failure.message)),
      (_) => emit(state.copyWith(isCached: false)),
    );
  }

  /// Rates the recipe
  Future<void> rateRecipe(double rating) async {
    if (state.recipe == null) return;

    emit(state.copyWith(status: RecipeDetailStatus.rating));

    final result = await _rateRecipeUseCase(
      RateRecipeParams(recipeId: state.recipe!.id, rating: rating),
    );

    result.fold(
      (failure) => emit(state.copyWith(
        status: RecipeDetailStatus.loaded,
        errorMessage: failure.message,
      )),
      (_) {
        // Update local rating
        final updatedRecipe = state.recipe!.copyWith(rating: rating);
        emit(state.copyWith(
          status: RecipeDetailStatus.loaded,
          recipe: updatedRecipe,
        ));
      },
    );
  }

  // Cooking mode methods

  /// Starts cooking mode (resets to first step)
  void startCookingMode() {
    emit(state.copyWith(currentStepIndex: 0));
  }

  /// Goes to the next step
  void nextStep() {
    if (!state.hasNextStep) return;
    emit(state.copyWith(currentStepIndex: state.currentStepIndex + 1));
  }

  /// Goes to the previous step
  void previousStep() {
    if (!state.hasPreviousStep) return;
    emit(state.copyWith(currentStepIndex: state.currentStepIndex - 1));
  }

  /// Goes to a specific step
  void goToStep(int index) {
    if (state.recipe == null) return;
    if (index < 0 || index >= state.recipe!.steps.length) return;
    emit(state.copyWith(currentStepIndex: index));
  }

  /// Clears any error
  void clearError() {
    emit(state.copyWith(clearError: true));
  }
}
