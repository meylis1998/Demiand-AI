import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/recipes/domain/entities/recipe.dart';
import 'package:demiand_ai/features/recipes/domain/repositories/recipe_repository.dart';
import 'package:demiand_ai/shared/domain/usecases/usecase.dart';
import 'package:fpdart/fpdart.dart';

/// Use case for updating an existing recipe
class UpdateRecipeUseCase implements UseCase<Recipe, Recipe> {
  /// Creates a UpdateRecipeUseCase
  const UpdateRecipeUseCase(this._repository);

  final RecipeRepository _repository;

  @override
  Future<Either<Failure, Recipe>> call(Recipe recipe) {
    return _repository.updateRecipe(recipe);
  }
}
