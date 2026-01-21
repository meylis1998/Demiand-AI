import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/shop/domain/entities/cart.dart';
import 'package:demiand_ai/features/shop/domain/repositories/shop_repository.dart';
import 'package:fpdart/fpdart.dart' hide Order;

/// Use case for getting the cart
class GetCartUseCase {
  /// Creates a GetCartUseCase
  const GetCartUseCase(this._repository);

  final ShopRepository _repository;

  /// Gets the current cart
  Future<Either<Failure, Cart>> call() {
    return _repository.getCart();
  }
}

/// Use case for adding to cart
class AddToCartUseCase {
  /// Creates an AddToCartUseCase
  const AddToCartUseCase(this._repository);

  final ShopRepository _repository;

  /// Adds a product to cart
  Future<Either<Failure, Cart>> call({
    required String productId,
    int quantity = 1,
  }) {
    return _repository.addToCart(productId: productId, quantity: quantity);
  }
}

/// Use case for updating cart item quantity
class UpdateCartItemUseCase {
  /// Creates an UpdateCartItemUseCase
  const UpdateCartItemUseCase(this._repository);

  final ShopRepository _repository;

  /// Updates the quantity of a cart item
  Future<Either<Failure, Cart>> call({
    required String productId,
    required int quantity,
  }) {
    return _repository.updateCartItemQuantity(
      productId: productId,
      quantity: quantity,
    );
  }
}

/// Use case for removing from cart
class RemoveFromCartUseCase {
  /// Creates a RemoveFromCartUseCase
  const RemoveFromCartUseCase(this._repository);

  final ShopRepository _repository;

  /// Removes a product from cart
  Future<Either<Failure, Cart>> call(String productId) {
    return _repository.removeFromCart(productId);
  }
}

/// Use case for clearing the cart
class ClearCartUseCase {
  /// Creates a ClearCartUseCase
  const ClearCartUseCase(this._repository);

  final ShopRepository _repository;

  /// Clears the cart
  Future<Either<Failure, Cart>> call() {
    return _repository.clearCart();
  }
}

/// Use case for applying a coupon
class ApplyCouponUseCase {
  /// Creates an ApplyCouponUseCase
  const ApplyCouponUseCase(this._repository);

  final ShopRepository _repository;

  /// Applies a coupon code
  Future<Either<Failure, Cart>> call(String couponCode) {
    return _repository.applyCoupon(couponCode);
  }
}

/// Use case for removing a coupon
class RemoveCouponUseCase {
  /// Creates a RemoveCouponUseCase
  const RemoveCouponUseCase(this._repository);

  final ShopRepository _repository;

  /// Removes the applied coupon
  Future<Either<Failure, Cart>> call() {
    return _repository.removeCoupon();
  }
}

/// Use case for placing an order
class PlaceOrderUseCase {
  /// Creates a PlaceOrderUseCase
  const PlaceOrderUseCase(this._repository);

  final ShopRepository _repository;

  /// Places an order
  Future<Either<Failure, Order>> call({
    required String shippingAddress,
    String? paymentMethodId,
  }) {
    return _repository.placeOrder(
      shippingAddress: shippingAddress,
      paymentMethodId: paymentMethodId,
    );
  }
}

/// Use case for getting order history
class GetOrderHistoryUseCase {
  /// Creates a GetOrderHistoryUseCase
  const GetOrderHistoryUseCase(this._repository);

  final ShopRepository _repository;

  /// Gets order history
  Future<Either<Failure, List<Order>>> call() {
    return _repository.getOrderHistory();
  }
}
