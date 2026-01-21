import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/recipes/domain/entities/recipe.dart';
import 'package:demiand_ai/features/recipes/domain/repositories/recipe_repository.dart';
import 'package:demiand_ai/shared/domain/usecases/usecase.dart';
import 'package:fpdart/fpdart.dart';

/// Use case for getting user's favorite recipes
class GetFavoriteRecipesUseCase implements UseCase<List<Recipe>, NoParams> {
  /// Creates a GetFavoriteRecipesUseCase
  const GetFavoriteRecipesUseCase(this._repository);

  final RecipeRepository _repository;

  @override
  Future<Either<Failure, List<Recipe>>> call(NoParams params) {
    return _repository.getFavoriteRecipes();
  }
}
