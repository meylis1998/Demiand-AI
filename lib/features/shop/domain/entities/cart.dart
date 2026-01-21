import 'package:demiand_ai/features/shop/domain/entities/product.dart';
import 'package:equatable/equatable.dart';

/// Represents a shopping cart
class Cart extends Equatable {
  /// Creates a Cart
  const Cart({
    this.items = const [],
    this.couponCode,
    this.discountAmount = 0,
  });

  /// Cart items
  final List<CartItem> items;

  /// Applied coupon code
  final String? couponCode;

  /// Discount amount from coupon
  final double discountAmount;

  /// Number of items in cart
  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  /// Subtotal before discounts
  double get subtotal =>
      items.fold(0, (sum, item) => sum + item.totalPrice);

  /// Total after discounts
  double get total => (subtotal - discountAmount).clamp(0, double.infinity);

  /// Whether cart is empty
  bool get isEmpty => items.isEmpty;

  /// Whether cart has items
  bool get isNotEmpty => items.isNotEmpty;

  /// Creates a copy with updated fields
  Cart copyWith({
    List<CartItem>? items,
    String? couponCode,
    double? discountAmount,
    bool clearCoupon = false,
  }) {
    return Cart(
      items: items ?? this.items,
      couponCode: clearCoupon ? null : couponCode ?? this.couponCode,
      discountAmount: clearCoupon ? 0 : discountAmount ?? this.discountAmount,
    );
  }

  @override
  List<Object?> get props => [items, couponCode, discountAmount];
}

/// Represents an item in the cart
class CartItem extends Equatable {
  /// Creates a CartItem
  const CartItem({
    required this.product,
    required this.quantity,
  });

  /// The product
  final Product product;

  /// Quantity in cart
  final int quantity;

  /// Total price for this item
  double get totalPrice => product.price * quantity;

  /// Creates a copy with updated quantity
  CartItem copyWith({
    Product? product,
    int? quantity,
  }) {
    return CartItem(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
    );
  }

  @override
  List<Object?> get props => [product, quantity];
}

/// Represents an order
class Order extends Equatable {
  /// Creates an Order
  const Order({
    required this.id,
    required this.items,
    required this.status,
    required this.createdAt,
    required this.total,
    this.shippingAddress,
    this.trackingNumber,
    this.estimatedDelivery,
  });

  /// Order ID
  final String id;

  /// Order items
  final List<CartItem> items;

  /// Order status
  final OrderStatus status;

  /// When the order was placed
  final DateTime createdAt;

  /// Order total
  final double total;

  /// Shipping address
  final String? shippingAddress;

  /// Tracking number
  final String? trackingNumber;

  /// Estimated delivery date
  final DateTime? estimatedDelivery;

  @override
  List<Object?> get props => [
        id,
        items,
        status,
        createdAt,
        total,
        shippingAddress,
        trackingNumber,
        estimatedDelivery,
      ];
}

/// Order status
enum OrderStatus {
  /// Order is pending
  pending,

  /// Order is confirmed
  confirmed,

  /// Order is being processed
  processing,

  /// Order has shipped
  shipped,

  /// Order is out for delivery
  outForDelivery,

  /// Order has been delivered
  delivered,

  /// Order was cancelled
  cancelled,

  /// Order was refunded
  refunded,
}
