import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/recipes/domain/entities/recipe.dart';
import 'package:demiand_ai/features/recipes/domain/repositories/recipe_repository.dart';
import 'package:demiand_ai/shared/domain/usecases/usecase.dart';
import 'package:fpdart/fpdart.dart';

/// Use case for searching recipes
class SearchRecipesUseCase implements UseCase<List<Recipe>, String> {
  /// Creates a SearchRecipesUseCase
  const SearchRecipesUseCase(this._repository);

  final RecipeRepository _repository;

  @override
  Future<Either<Failure, List<Recipe>>> call(String query) {
    return _repository.searchRecipes(query);
  }
}
