import 'package:demiand_ai/core/api/api_client.dart';
import 'package:demiand_ai/features/shop/data/models/cart_model.dart';
import 'package:demiand_ai/features/shop/data/models/product_model.dart';
import 'package:demiand_ai/features/shop/domain/entities/cart.dart';
import 'package:demiand_ai/features/shop/domain/entities/product.dart';
import 'package:demiand_ai/features/shop/domain/repositories/shop_repository.dart';
import 'package:uuid/uuid.dart';

/// Remote data source for shop API
abstract class ShopRemoteDataSource {
  /// Gets products
  Future<List<ProductModel>> getProducts({
    ProductCategory? category,
    String? searchQuery,
    ProductSortBy sortBy,
    int page,
    int limit,
  });

  /// Gets a product by ID
  Future<ProductModel> getProductById(String productId);

  /// Gets featured products
  Future<List<ProductModel>> getFeaturedProducts();

  /// Gets deals of the day
  Future<List<ProductModel>> getDealsOfTheDay();

  /// Gets recommendations
  Future<List<ProductModel>> getRecommendations({
    String? recipeId,
    String? productId,
  });

  /// Gets the cart
  Future<CartModel> getCart();

  /// Adds to cart
  Future<CartModel> addToCart({required String productId, int quantity});

  /// Updates cart item
  Future<CartModel> updateCartItemQuantity({
    required String productId,
    required int quantity,
  });

  /// Removes from cart
  Future<CartModel> removeFromCart(String productId);

  /// Clears cart
  Future<CartModel> clearCart();

  /// Applies coupon
  Future<CartModel> applyCoupon(String couponCode);

  /// Removes coupon
  Future<CartModel> removeCoupon();

  /// Gets order history
  Future<List<OrderModel>> getOrderHistory();

  /// Gets order by ID
  Future<OrderModel> getOrderById(String orderId);

  /// Places order
  Future<OrderModel> placeOrder({
    required String shippingAddress,
    String? paymentMethodId,
  });

  /// Searches products
  Future<List<ProductModel>> searchProducts(String query);
}

/// Implementation of ShopRemoteDataSource
class ShopRemoteDataSourceImpl implements ShopRemoteDataSource {
  /// Creates a ShopRemoteDataSourceImpl
  ShopRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;
  final _uuid = const Uuid();

  // In-memory cart for mock implementation
  Cart _mockCart = const Cart();

  @override
  Future<List<ProductModel>> getProducts({
    ProductCategory? category,
    String? searchQuery,
    ProductSortBy sortBy = ProductSortBy.relevance,
    int page = 1,
    int limit = 20,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    var products = _generateMockProducts(20);

    if (category != null) {
      products = products.where((p) => p.category == category).toList();
    }

    if (searchQuery != null && searchQuery.isNotEmpty) {
      final query = searchQuery.toLowerCase();
      products = products.where((p) =>
          p.name.toLowerCase().contains(query) ||
          (p.description?.toLowerCase().contains(query) ?? false)).toList();
    }

    return products;
  }

  @override
  Future<ProductModel> getProductById(String productId) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return _generateMockProduct(productId);
  }

  @override
  Future<List<ProductModel>> getFeaturedProducts() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return _generateMockProducts(6);
  }

  @override
  Future<List<ProductModel>> getDealsOfTheDay() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return _generateMockProducts(4).map((p) => ProductModel(
      id: p.id,
      name: p.name,
      description: p.description,
      price: p.price * 0.7,
      originalPrice: p.price,
      discountPercentage: 30,
      category: p.category,
      images: p.images,
      rating: p.rating,
      reviewsCount: p.reviewsCount,
    )).toList();
  }

  @override
  Future<List<ProductModel>> getRecommendations({
    String? recipeId,
    String? productId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return _generateMockProducts(5);
  }

  @override
  Future<CartModel> getCart() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return CartModel.fromEntity(_mockCart);
  }

  @override
  Future<CartModel> addToCart({required String productId, int quantity = 1}) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final product = await getProductById(productId);

    final existingIndex = _mockCart.items.indexWhere(
      (item) => item.product.id == productId,
    );

    List<CartItem> updatedItems;
    if (existingIndex >= 0) {
      final existingItem = _mockCart.items[existingIndex];
      updatedItems = List<CartItem>.from(_mockCart.items);
      updatedItems[existingIndex] = CartItem(
        product: existingItem.product,
        quantity: existingItem.quantity + quantity,
      );
    } else {
      updatedItems = [
        ..._mockCart.items,
        CartItem(product: product, quantity: quantity),
      ];
    }

    _mockCart = _mockCart.copyWith(items: updatedItems);
    return CartModel.fromEntity(_mockCart);
  }

  @override
  Future<CartModel> updateCartItemQuantity({
    required String productId,
    required int quantity,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));

    if (quantity <= 0) {
      return removeFromCart(productId);
    }

    final updatedItems = _mockCart.items.map((item) {
      if (item.product.id == productId) {
        return CartItem(product: item.product, quantity: quantity);
      }
      return item;
    }).toList();

    _mockCart = _mockCart.copyWith(items: updatedItems);
    return CartModel.fromEntity(_mockCart);
  }

  @override
  Future<CartModel> removeFromCart(String productId) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));

    final updatedItems = _mockCart.items
        .where((item) => item.product.id != productId)
        .toList();

    _mockCart = _mockCart.copyWith(items: updatedItems);
    return CartModel.fromEntity(_mockCart);
  }

  @override
  Future<CartModel> clearCart() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    _mockCart = const Cart();
    return CartModel.fromEntity(_mockCart);
  }

  @override
  Future<CartModel> applyCoupon(String couponCode) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));

    // Mock coupon validation
    if (couponCode.toUpperCase() == 'SAVE10') {
      _mockCart = _mockCart.copyWith(
        couponCode: couponCode,
        discountAmount: _mockCart.subtotal * 0.1,
      );
    } else if (couponCode.toUpperCase() == 'SAVE20') {
      _mockCart = _mockCart.copyWith(
        couponCode: couponCode,
        discountAmount: _mockCart.subtotal * 0.2,
      );
    }

    return CartModel.fromEntity(_mockCart);
  }

  @override
  Future<CartModel> removeCoupon() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    _mockCart = _mockCart.copyWith(clearCoupon: true);
    return CartModel.fromEntity(_mockCart);
  }

  @override
  Future<List<OrderModel>> getOrderHistory() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    return _generateMockOrders(3);
  }

  @override
  Future<OrderModel> getOrderById(String orderId) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return _generateMockOrders(1).first;
  }

  @override
  Future<OrderModel> placeOrder({
    required String shippingAddress,
    String? paymentMethodId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));

    final order = OrderModel(
      id: _uuid.v4(),
      items: _mockCart.items,
      status: OrderStatus.confirmed,
      createdAt: DateTime.now(),
      total: _mockCart.total,
      shippingAddress: shippingAddress,
      estimatedDelivery: DateTime.now().add(const Duration(days: 5)),
    );

    // Clear cart after order
    _mockCart = const Cart();

    return order;
  }

  @override
  Future<List<ProductModel>> searchProducts(String query) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return getProducts(searchQuery: query);
  }

  List<ProductModel> _generateMockProducts(int count) {
    return List.generate(count, (i) => _generateMockProduct('product_$i'));
  }

  ProductModel _generateMockProduct(String productId) {
    final categories = ProductCategory.values;
    final categoryIndex = productId.hashCode % categories.length;
    final category = categories[categoryIndex];

    final names = _getProductNamesForCategory(category);
    final nameIndex = productId.hashCode % names.length;

    return ProductModel(
      id: productId,
      name: names[nameIndex],
      description: 'High-quality ${names[nameIndex].toLowerCase()} for your kitchen.',
      price: 29.99 + (productId.hashCode % 200),
      category: category,
      images: [
        'https://picsum.photos/seed/$productId/400/400',
      ],
      rating: 3.5 + (productId.hashCode % 15) / 10,
      reviewsCount: productId.hashCode % 500,
      inStock: productId.hashCode % 5 != 0,
      brand: 'KitchenPro',
    );
  }

  List<String> _getProductNamesForCategory(ProductCategory category) {
    switch (category) {
      case ProductCategory.appliances:
        return ['Blender', 'Toaster', 'Coffee Maker', 'Air Fryer', 'Mixer'];
      case ProductCategory.cookware:
        return ['Frying Pan', 'Saucepan', 'Dutch Oven', 'Wok', 'Grill Pan'];
      case ProductCategory.utensils:
        return ['Chef Knife', 'Spatula Set', 'Tongs', 'Whisk', 'Ladle'];
      case ProductCategory.ingredients:
        return ['Olive Oil', 'Spice Set', 'Sea Salt', 'Vanilla Extract', 'Flour'];
      case ProductCategory.accessories:
        return ['Cutting Board', 'Measuring Cups', 'Timer', 'Apron', 'Oven Mitts'];
      case ProductCategory.smartDevices:
        return ['Smart Scale', 'Thermometer', 'Timer', 'Recipe Display', 'Smart Plug'];
      case ProductCategory.storage:
        return ['Container Set', 'Spice Rack', 'Pantry Organizer', 'Bag Sealer', 'Jars'];
      case ProductCategory.other:
        return ['Kitchen Tool', 'Accessory', 'Gadget', 'Equipment', 'Supplies'];
    }
  }

  List<OrderModel> _generateMockOrders(int count) {
    return List.generate(count, (i) {
      final products = _generateMockProducts(2);
      final items = products.map((p) => CartItem(product: p, quantity: 1)).toList();
      final total = items.fold<double>(0, (sum, item) => sum + item.totalPrice);

      return OrderModel(
        id: _uuid.v4(),
        items: items,
        status: OrderStatus.values[i % OrderStatus.values.length],
        createdAt: DateTime.now().subtract(Duration(days: i * 7)),
        total: total,
        shippingAddress: '123 Main St, City, State 12345',
        estimatedDelivery: DateTime.now().add(Duration(days: 5 - i)),
      );
    });
  }
}
