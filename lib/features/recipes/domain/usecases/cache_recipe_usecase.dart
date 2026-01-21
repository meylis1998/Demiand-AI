import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/recipes/domain/entities/recipe.dart';
import 'package:demiand_ai/features/recipes/domain/repositories/recipe_repository.dart';
import 'package:demiand_ai/shared/domain/usecases/usecase.dart';
import 'package:fpdart/fpdart.dart';

/// Use case for caching a recipe for offline access
class CacheRecipeUseCase implements UseCase<void, Recipe> {
  /// Creates a CacheRecipeUseCase
  const CacheRecipeUseCase(this._repository);

  final RecipeRepository _repository;

  @override
  Future<Either<Failure, void>> call(Recipe recipe) {
    return _repository.cacheRecipe(recipe);
  }
}
