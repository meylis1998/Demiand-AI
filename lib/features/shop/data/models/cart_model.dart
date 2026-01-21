import 'package:demiand_ai/features/shop/data/models/product_model.dart';
import 'package:demiand_ai/features/shop/domain/entities/cart.dart';
import 'package:demiand_ai/features/shop/domain/entities/product.dart';

/// Data model for Cart
class CartModel extends Cart {
  /// Creates a CartModel
  const CartModel({
    super.items = const [],
    super.couponCode,
    super.discountAmount = 0,
  });

  /// Creates a CartModel from JSON
  factory CartModel.fromJson(Map<String, dynamic> json) {
    return CartModel(
      items: (json['items'] as List<dynamic>?)
              ?.map((e) => CartItemModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      couponCode: json['coupon_code'] as String?,
      discountAmount: (json['discount_amount'] as num?)?.toDouble() ?? 0,
    );
  }

  /// Creates a CartModel from domain entity
  factory CartModel.fromEntity(Cart cart) {
    return CartModel(
      items: cart.items,
      couponCode: cart.couponCode,
      discountAmount: cart.discountAmount,
    );
  }

  /// Converts to JSON
  Map<String, dynamic> toJson() {
    return {
      'items': items.map((e) => CartItemModel.fromEntity(e).toJson()).toList(),
      'coupon_code': couponCode,
      'discount_amount': discountAmount,
    };
  }
}

/// Data model for CartItem
class CartItemModel extends CartItem {
  /// Creates a CartItemModel
  const CartItemModel({
    required super.product,
    required super.quantity,
  });

  /// Creates a CartItemModel from JSON
  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      product: ProductModel.fromJson(json['product'] as Map<String, dynamic>),
      quantity: json['quantity'] as int,
    );
  }

  /// Creates a CartItemModel from domain entity
  factory CartItemModel.fromEntity(CartItem item) {
    return CartItemModel(
      product: item.product,
      quantity: item.quantity,
    );
  }

  /// Converts to JSON
  Map<String, dynamic> toJson() {
    return {
      'product': ProductModel.fromEntity(product).toJson(),
      'quantity': quantity,
    };
  }
}

/// Data model for Order
class OrderModel extends Order {
  /// Creates an OrderModel
  const OrderModel({
    required super.id,
    required super.items,
    required super.status,
    required super.createdAt,
    required super.total,
    super.shippingAddress,
    super.trackingNumber,
    super.estimatedDelivery,
  });

  /// Creates an OrderModel from JSON
  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] as String,
      items: (json['items'] as List<dynamic>)
          .map((e) => CartItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      status: OrderStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => OrderStatus.pending,
      ),
      createdAt: DateTime.parse(json['created_at'] as String),
      total: (json['total'] as num).toDouble(),
      shippingAddress: json['shipping_address'] as String?,
      trackingNumber: json['tracking_number'] as String?,
      estimatedDelivery: json['estimated_delivery'] != null
          ? DateTime.parse(json['estimated_delivery'] as String)
          : null,
    );
  }

  /// Converts to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'items': items.map((e) => CartItemModel.fromEntity(e).toJson()).toList(),
      'status': status.name,
      'created_at': createdAt.toIso8601String(),
      'total': total,
      'shipping_address': shippingAddress,
      'tracking_number': trackingNumber,
      'estimated_delivery': estimatedDelivery?.toIso8601String(),
    };
  }
}
