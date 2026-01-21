import 'package:demiand_ai/features/shop/domain/entities/cart.dart';
import 'package:demiand_ai/features/shop/domain/entities/product.dart';
import 'package:equatable/equatable.dart';

/// State for the shop
class ShopState extends Equatable {
  /// Creates a ShopState
  const ShopState({
    this.products = const [],
    this.featuredProducts = const [],
    this.dealsOfTheDay = const [],
    this.cart = const Cart(),
    this.status = ShopStatus.initial,
    this.error,
    this.selectedCategory,
    this.searchQuery,
    this.currentPage = 1,
    this.hasReachedEnd = false,
  });

  /// List of products
  final List<Product> products;

  /// Featured products
  final List<Product> featuredProducts;

  /// Deals of the day
  final List<Product> dealsOfTheDay;

  /// Shopping cart
  final Cart cart;

  /// Current status
  final ShopStatus status;

  /// Error message
  final String? error;

  /// Selected category filter
  final ProductCategory? selectedCategory;

  /// Current search query
  final String? searchQuery;

  /// Current page for pagination
  final int currentPage;

  /// Whether all products have been loaded
  final bool hasReachedEnd;

  /// Whether loading
  bool get isLoading => status == ShopStatus.loading;

  /// Creates a copy with updated fields
  ShopState copyWith({
    List<Product>? products,
    List<Product>? featuredProducts,
    List<Product>? dealsOfTheDay,
    Cart? cart,
    ShopStatus? status,
    String? error,
    ProductCategory? selectedCategory,
    String? searchQuery,
    int? currentPage,
    bool? hasReachedEnd,
    bool clearError = false,
    bool clearCategory = false,
    bool clearSearchQuery = false,
  }) {
    return ShopState(
      products: products ?? this.products,
      featuredProducts: featuredProducts ?? this.featuredProducts,
      dealsOfTheDay: dealsOfTheDay ?? this.dealsOfTheDay,
      cart: cart ?? this.cart,
      status: status ?? this.status,
      error: clearError ? null : error ?? this.error,
      selectedCategory:
          clearCategory ? null : selectedCategory ?? this.selectedCategory,
      searchQuery:
          clearSearchQuery ? null : searchQuery ?? this.searchQuery,
      currentPage: currentPage ?? this.currentPage,
      hasReachedEnd: hasReachedEnd ?? this.hasReachedEnd,
    );
  }

  @override
  List<Object?> get props => [
        products,
        featuredProducts,
        dealsOfTheDay,
        cart,
        status,
        error,
        selectedCategory,
        searchQuery,
        currentPage,
        hasReachedEnd,
      ];
}

/// Status of the shop
enum ShopStatus {
  /// Initial state
  initial,

  /// Loading
  loading,

  /// Loading more
  loadingMore,

  /// Loaded
  loaded,

  /// Error
  error,
}
