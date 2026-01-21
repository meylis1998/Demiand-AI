import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/recipes/domain/repositories/recipe_repository.dart';
import 'package:demiand_ai/shared/domain/usecases/usecase.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

/// Use case for toggling recipe favorite status
class ToggleFavoriteUseCase implements UseCase<void, ToggleFavoriteParams> {
  /// Creates a ToggleFavoriteUseCase
  const ToggleFavoriteUseCase(this._repository);

  final RecipeRepository _repository;

  @override
  Future<Either<Failure, void>> call(ToggleFavoriteParams params) {
    if (params.isFavorite) {
      return _repository.removeFromFavorites(params.recipeId);
    } else {
      return _repository.addToFavorites(params.recipeId);
    }
  }
}

/// Parameters for ToggleFavoriteUseCase
class ToggleFavoriteParams extends Equatable {
  /// Creates ToggleFavoriteParams
  const ToggleFavoriteParams({
    required this.recipeId,
    required this.isFavorite,
  });

  /// Recipe ID
  final String recipeId;

  /// Current favorite status (true = currently favorite, will be removed)
  final bool isFavorite;

  @override
  List<Object?> get props => [recipeId, isFavorite];
}
