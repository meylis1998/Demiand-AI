import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/recipes/domain/repositories/recipe_repository.dart';
import 'package:demiand_ai/shared/domain/usecases/usecase.dart';
import 'package:fpdart/fpdart.dart';

/// Use case for deleting a recipe
class DeleteRecipeUseCase implements UseCase<void, String> {
  /// Creates a DeleteRecipeUseCase
  const DeleteRecipeUseCase(this._repository);

  final RecipeRepository _repository;

  @override
  Future<Either<Failure, void>> call(String recipeId) {
    return _repository.deleteRecipe(recipeId);
  }
}
