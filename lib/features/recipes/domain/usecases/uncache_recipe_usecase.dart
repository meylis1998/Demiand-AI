import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/recipes/domain/repositories/recipe_repository.dart';
import 'package:demiand_ai/shared/domain/usecases/usecase.dart';
import 'package:fpdart/fpdart.dart';

/// Use case for removing a recipe from cache
class UncacheRecipeUseCase implements UseCase<void, String> {
  /// Creates a UncacheRecipeUseCase
  const UncacheRecipeUseCase(this._repository);

  final RecipeRepository _repository;

  @override
  Future<Either<Failure, void>> call(String recipeId) {
    return _repository.uncacheRecipe(recipeId);
  }
}
