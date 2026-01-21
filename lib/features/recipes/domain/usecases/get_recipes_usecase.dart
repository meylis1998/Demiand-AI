import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/recipes/domain/entities/recipe.dart';
import 'package:demiand_ai/features/recipes/domain/repositories/recipe_repository.dart';
import 'package:demiand_ai/shared/domain/entities/pagination.dart';
import 'package:demiand_ai/shared/domain/usecases/usecase.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

/// Use case for getting paginated list of recipes
class GetRecipesUseCase
    implements UseCase<PaginatedResult<Recipe>, GetRecipesParams> {
  /// Creates a GetRecipesUseCase
  const GetRecipesUseCase(this._repository);

  final RecipeRepository _repository;

  @override
  Future<Either<Failure, PaginatedResult<Recipe>>> call(
    GetRecipesParams params,
  ) {
    return _repository.getRecipes(
      page: params.page,
      pageSize: params.pageSize,
      filter: params.filter,
      sort: params.sort,
    );
  }
}

/// Parameters for GetRecipesUseCase
class GetRecipesParams extends Equatable {
  /// Creates GetRecipesParams
  const GetRecipesParams({
    this.page = 1,
    this.pageSize = 20,
    this.filter,
    this.sort = RecipeSort.newest,
  });

  /// Page number (1-indexed)
  final int page;

  /// Number of items per page
  final int pageSize;

  /// Optional filter
  final RecipeFilter? filter;

  /// Sort order
  final RecipeSort sort;

  @override
  List<Object?> get props => [page, pageSize, filter, sort];
}
