import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/recipes/domain/repositories/recipe_repository.dart';
import 'package:demiand_ai/shared/domain/usecases/usecase.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

/// Use case for rating a recipe
class RateRecipeUseCase implements UseCase<void, RateRecipeParams> {
  /// Creates a RateRecipeUseCase
  const RateRecipeUseCase(this._repository);

  final RecipeRepository _repository;

  @override
  Future<Either<Failure, void>> call(RateRecipeParams params) {
    return _repository.rateRecipe(params.recipeId, params.rating);
  }
}

/// Parameters for RateRecipeUseCase
class RateRecipeParams extends Equatable {
  /// Creates RateRecipeParams
  const RateRecipeParams({
    required this.recipeId,
    required this.rating,
  }) : assert(rating >= 0 && rating <= 5, 'Rating must be between 0 and 5');

  /// Recipe ID
  final String recipeId;

  /// Rating value (0-5)
  final double rating;

  @override
  List<Object?> get props => [recipeId, rating];
}
