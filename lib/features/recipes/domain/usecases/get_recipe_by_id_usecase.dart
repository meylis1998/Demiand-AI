import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/recipes/domain/entities/recipe.dart';
import 'package:demiand_ai/features/recipes/domain/repositories/recipe_repository.dart';
import 'package:demiand_ai/shared/domain/usecases/usecase.dart';
import 'package:fpdart/fpdart.dart';

/// Use case for getting a recipe by ID
class GetRecipeByIdUseCase implements UseCase<Recipe, String> {
  /// Creates a GetRecipeByIdUseCase
  const GetRecipeByIdUseCase(this._repository);

  final RecipeRepository _repository;

  @override
  Future<Either<Failure, Recipe>> call(String recipeId) {
    return _repository.getRecipeById(recipeId);
  }
}
