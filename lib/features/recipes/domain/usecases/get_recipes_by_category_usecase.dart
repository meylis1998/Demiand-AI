import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/recipes/domain/entities/recipe.dart';
import 'package:demiand_ai/features/recipes/domain/repositories/recipe_repository.dart';
import 'package:demiand_ai/shared/domain/usecases/usecase.dart';
import 'package:fpdart/fpdart.dart';

/// Use case for getting recipes by category
class GetRecipesByCategoryUseCase
    implements UseCase<List<Recipe>, RecipeCategory> {
  /// Creates a GetRecipesByCategoryUseCase
  const GetRecipesByCategoryUseCase(this._repository);

  final RecipeRepository _repository;

  @override
  Future<Either<Failure, List<Recipe>>> call(RecipeCategory category) {
    return _repository.getRecipesByCategory(category);
  }
}
