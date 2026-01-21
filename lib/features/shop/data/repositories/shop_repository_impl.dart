import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/shop/data/datasources/shop_remote_datasource.dart';
import 'package:demiand_ai/features/shop/domain/entities/cart.dart';
import 'package:demiand_ai/features/shop/domain/entities/product.dart';
import 'package:demiand_ai/features/shop/domain/repositories/shop_repository.dart';
import 'package:fpdart/fpdart.dart' hide Order;

/// Implementation of ShopRepository
class ShopRepositoryImpl implements ShopRepository {
  /// Creates a ShopRepositoryImpl
  ShopRepositoryImpl({
    required ShopRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  final ShopRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, List<Product>>> getProducts({
    ProductCategory? category,
    String? searchQuery,
    ProductSortBy sortBy = ProductSortBy.relevance,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final products = await _remoteDataSource.getProducts(
        category: category,
        searchQuery: searchQuery,
        sortBy: sortBy,
        page: page,
        limit: limit,
      );
      return Right(products);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Product>> getProductById(String productId) async {
    try {
      final product = await _remoteDataSource.getProductById(productId);
      return Right(product);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Product>>> getFeaturedProducts() async {
    try {
      final products = await _remoteDataSource.getFeaturedProducts();
      return Right(products);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Product>>> getDealsOfTheDay() async {
    try {
      final products = await _remoteDataSource.getDealsOfTheDay();
      return Right(products);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Product>>> getRecommendations({
    String? recipeId,
    String? productId,
  }) async {
    try {
      final products = await _remoteDataSource.getRecommendations(
        recipeId: recipeId,
        productId: productId,
      );
      return Right(products);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Cart>> getCart() async {
    try {
      final cart = await _remoteDataSource.getCart();
      return Right(cart);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Cart>> addToCart({
    required String productId,
    int quantity = 1,
  }) async {
    try {
      final cart = await _remoteDataSource.addToCart(
        productId: productId,
        quantity: quantity,
      );
      return Right(cart);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Cart>> updateCartItemQuantity({
    required String productId,
    required int quantity,
  }) async {
    try {
      final cart = await _remoteDataSource.updateCartItemQuantity(
        productId: productId,
        quantity: quantity,
      );
      return Right(cart);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Cart>> removeFromCart(String productId) async {
    try {
      final cart = await _remoteDataSource.removeFromCart(productId);
      return Right(cart);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Cart>> clearCart() async {
    try {
      final cart = await _remoteDataSource.clearCart();
      return Right(cart);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Cart>> applyCoupon(String couponCode) async {
    try {
      final cart = await _remoteDataSource.applyCoupon(couponCode);
      return Right(cart);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Cart>> removeCoupon() async {
    try {
      final cart = await _remoteDataSource.removeCoupon();
      return Right(cart);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Order>>> getOrderHistory() async {
    try {
      final orders = await _remoteDataSource.getOrderHistory();
      return Right(orders);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Order>> getOrderById(String orderId) async {
    try {
      final order = await _remoteDataSource.getOrderById(orderId);
      return Right(order);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Order>> placeOrder({
    required String shippingAddress,
    String? paymentMethodId,
  }) async {
    try {
      final order = await _remoteDataSource.placeOrder(
        shippingAddress: shippingAddress,
        paymentMethodId: paymentMethodId,
      );
      return Right(order);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Product>>> searchProducts(String query) async {
    try {
      final products = await _remoteDataSource.searchProducts(query);
      return Right(products);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
