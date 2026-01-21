import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/shop/domain/entities/product.dart';
import 'package:demiand_ai/features/shop/domain/repositories/shop_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Use case for getting products
class GetProductsUseCase {
  /// Creates a GetProductsUseCase
  const GetProductsUseCase(this._repository);

  final ShopRepository _repository;

  /// Gets products with optional filtering
  Future<Either<Failure, List<Product>>> call({
    ProductCategory? category,
    String? searchQuery,
    ProductSortBy sortBy = ProductSortBy.relevance,
    int page = 1,
    int limit = 20,
  }) {
    return _repository.getProducts(
      category: category,
      searchQuery: searchQuery,
      sortBy: sortBy,
      page: page,
      limit: limit,
    );
  }
}

/// Use case for getting a product by ID
class GetProductByIdUseCase {
  /// Creates a GetProductByIdUseCase
  const GetProductByIdUseCase(this._repository);

  final ShopRepository _repository;

  /// Gets a product by ID
  Future<Either<Failure, Product>> call(String productId) {
    return _repository.getProductById(productId);
  }
}

/// Use case for getting featured products
class GetFeaturedProductsUseCase {
  /// Creates a GetFeaturedProductsUseCase
  const GetFeaturedProductsUseCase(this._repository);

  final ShopRepository _repository;

  /// Gets featured products
  Future<Either<Failure, List<Product>>> call() {
    return _repository.getFeaturedProducts();
  }
}

/// Use case for getting deals of the day
class GetDealsOfTheDayUseCase {
  /// Creates a GetDealsOfTheDayUseCase
  const GetDealsOfTheDayUseCase(this._repository);

  final ShopRepository _repository;

  /// Gets deals of the day
  Future<Either<Failure, List<Product>>> call() {
    return _repository.getDealsOfTheDay();
  }
}

/// Use case for getting product recommendations
class GetProductRecommendationsUseCase {
  /// Creates a GetProductRecommendationsUseCase
  const GetProductRecommendationsUseCase(this._repository);

  final ShopRepository _repository;

  /// Gets recommendations based on recipe or product
  Future<Either<Failure, List<Product>>> call({
    String? recipeId,
    String? productId,
  }) {
    return _repository.getRecommendations(
      recipeId: recipeId,
      productId: productId,
    );
  }
}

/// Use case for searching products
class SearchShopProductsUseCase {
  /// Creates a SearchShopProductsUseCase
  const SearchShopProductsUseCase(this._repository);

  final ShopRepository _repository;

  /// Searches for products
  Future<Either<Failure, List<Product>>> call(String query) {
    return _repository.searchProducts(query);
  }
}
