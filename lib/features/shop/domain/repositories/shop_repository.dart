import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/shop/domain/entities/cart.dart';
import 'package:demiand_ai/features/shop/domain/entities/product.dart';
import 'package:fpdart/fpdart.dart' hide Order;

/// Repository interface for shop operations
abstract class ShopRepository {
  /// Gets all products
  Future<Either<Failure, List<Product>>> getProducts({
    ProductCategory? category,
    String? searchQuery,
    ProductSortBy sortBy = ProductSortBy.relevance,
    int page = 1,
    int limit = 20,
  });

  /// Gets a product by ID
  Future<Either<Failure, Product>> getProductById(String productId);

  /// Gets featured products
  Future<Either<Failure, List<Product>>> getFeaturedProducts();

  /// Gets products on sale
  Future<Either<Failure, List<Product>>> getDealsOfTheDay();

  /// Gets product recommendations
  Future<Either<Failure, List<Product>>> getRecommendations({
    String? recipeId,
    String? productId,
  });

  /// Gets the current cart
  Future<Either<Failure, Cart>> getCart();

  /// Adds a product to cart
  Future<Either<Failure, Cart>> addToCart({
    required String productId,
    int quantity = 1,
  });

  /// Updates cart item quantity
  Future<Either<Failure, Cart>> updateCartItemQuantity({
    required String productId,
    required int quantity,
  });

  /// Removes a product from cart
  Future<Either<Failure, Cart>> removeFromCart(String productId);

  /// Clears the cart
  Future<Either<Failure, Cart>> clearCart();

  /// Applies a coupon code
  Future<Either<Failure, Cart>> applyCoupon(String couponCode);

  /// Removes the applied coupon
  Future<Either<Failure, Cart>> removeCoupon();

  /// Gets order history
  Future<Either<Failure, List<Order>>> getOrderHistory();

  /// Gets an order by ID
  Future<Either<Failure, Order>> getOrderById(String orderId);

  /// Places an order
  Future<Either<Failure, Order>> placeOrder({
    required String shippingAddress,
    String? paymentMethodId,
  });

  /// Searches products
  Future<Either<Failure, List<Product>>> searchProducts(String query);
}

/// Sort options for products
enum ProductSortBy {
  /// Sort by relevance
  relevance,

  /// Sort by price low to high
  priceLowToHigh,

  /// Sort by price high to low
  priceHighToLow,

  /// Sort by rating
  rating,

  /// Sort by newest
  newest,

  /// Sort by popularity
  popularity,
}
