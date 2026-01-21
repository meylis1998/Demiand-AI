import 'package:demiand_ai/features/shop/domain/entities/product.dart';
import 'package:demiand_ai/features/shop/domain/usecases/cart_usecases.dart';
import 'package:demiand_ai/features/shop/domain/usecases/product_usecases.dart';
import 'package:demiand_ai/features/shop/presentation/cubit/shop_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Cubit for managing the shop
class ShopCubit extends Cubit<ShopState> {
  /// Creates a ShopCubit
  ShopCubit({
    required GetProductsUseCase getProductsUseCase,
    required GetFeaturedProductsUseCase getFeaturedProductsUseCase,
    required GetDealsOfTheDayUseCase getDealsOfTheDayUseCase,
    required GetCartUseCase getCartUseCase,
    required AddToCartUseCase addToCartUseCase,
    required UpdateCartItemUseCase updateCartItemUseCase,
    required RemoveFromCartUseCase removeFromCartUseCase,
  })  : _getProductsUseCase = getProductsUseCase,
        _getFeaturedProductsUseCase = getFeaturedProductsUseCase,
        _getDealsOfTheDayUseCase = getDealsOfTheDayUseCase,
        _getCartUseCase = getCartUseCase,
        _addToCartUseCase = addToCartUseCase,
        _updateCartItemUseCase = updateCartItemUseCase,
        _removeFromCartUseCase = removeFromCartUseCase,
        super(const ShopState());

  final GetProductsUseCase _getProductsUseCase;
  final GetFeaturedProductsUseCase _getFeaturedProductsUseCase;
  final GetDealsOfTheDayUseCase _getDealsOfTheDayUseCase;
  final GetCartUseCase _getCartUseCase;
  final AddToCartUseCase _addToCartUseCase;
  final UpdateCartItemUseCase _updateCartItemUseCase;
  final RemoveFromCartUseCase _removeFromCartUseCase;

  static const _pageSize = 20;

  /// Loads the shop data
  Future<void> loadShop() async {
    emit(state.copyWith(status: ShopStatus.loading));

    // Load all data in parallel
    await Future.wait([
      _loadProducts(),
      _loadFeaturedProducts(),
      _loadDealsOfTheDay(),
      _loadCart(),
    ]);

    emit(state.copyWith(status: ShopStatus.loaded));
  }

  Future<void> _loadProducts() async {
    final result = await _getProductsUseCase(
      category: state.selectedCategory,
      searchQuery: state.searchQuery,
      page: 1,
      limit: _pageSize,
    );

    result.fold(
      (failure) => emit(state.copyWith(error: failure.message)),
      (products) => emit(state.copyWith(
        products: products,
        currentPage: 1,
        hasReachedEnd: products.length < _pageSize,
      )),
    );
  }

  Future<void> _loadFeaturedProducts() async {
    final result = await _getFeaturedProductsUseCase();
    result.fold(
      (_) {}, // Ignore errors for featured
      (products) => emit(state.copyWith(featuredProducts: products)),
    );
  }

  Future<void> _loadDealsOfTheDay() async {
    final result = await _getDealsOfTheDayUseCase();
    result.fold(
      (_) {}, // Ignore errors for deals
      (products) => emit(state.copyWith(dealsOfTheDay: products)),
    );
  }

  Future<void> _loadCart() async {
    final result = await _getCartUseCase();
    result.fold(
      (_) {}, // Ignore cart errors
      (cart) => emit(state.copyWith(cart: cart)),
    );
  }

  /// Loads more products
  Future<void> loadMore() async {
    if (state.isLoading || state.hasReachedEnd) return;

    emit(state.copyWith(status: ShopStatus.loadingMore));

    final nextPage = state.currentPage + 1;
    final result = await _getProductsUseCase(
      category: state.selectedCategory,
      searchQuery: state.searchQuery,
      page: nextPage,
      limit: _pageSize,
    );

    result.fold(
      (failure) => emit(state.copyWith(
        status: ShopStatus.loaded,
        error: failure.message,
      )),
      (products) => emit(state.copyWith(
        status: ShopStatus.loaded,
        products: [...state.products, ...products],
        currentPage: nextPage,
        hasReachedEnd: products.length < _pageSize,
      )),
    );
  }

  /// Filters by category
  Future<void> filterByCategory(ProductCategory? category) async {
    emit(state.copyWith(
      selectedCategory: category,
      clearCategory: category == null,
      status: ShopStatus.loading,
    ));
    await _loadProducts();
    emit(state.copyWith(status: ShopStatus.loaded));
  }

  /// Searches products
  Future<void> search(String query) async {
    emit(state.copyWith(
      searchQuery: query.isEmpty ? null : query,
      clearSearchQuery: query.isEmpty,
      status: ShopStatus.loading,
    ));
    await _loadProducts();
    emit(state.copyWith(status: ShopStatus.loaded));
  }

  /// Adds a product to cart
  Future<void> addToCart(String productId, {int quantity = 1}) async {
    final result = await _addToCartUseCase(
      productId: productId,
      quantity: quantity,
    );

    result.fold(
      (failure) => emit(state.copyWith(error: failure.message)),
      (cart) => emit(state.copyWith(cart: cart)),
    );
  }

  /// Updates cart item quantity
  Future<void> updateCartItemQuantity(String productId, int quantity) async {
    final result = await _updateCartItemUseCase(
      productId: productId,
      quantity: quantity,
    );

    result.fold(
      (failure) => emit(state.copyWith(error: failure.message)),
      (cart) => emit(state.copyWith(cart: cart)),
    );
  }

  /// Removes from cart
  Future<void> removeFromCart(String productId) async {
    final result = await _removeFromCartUseCase(productId);

    result.fold(
      (failure) => emit(state.copyWith(error: failure.message)),
      (cart) => emit(state.copyWith(cart: cart)),
    );
  }

  /// Refreshes the shop
  Future<void> refresh() async {
    await loadShop();
  }

  /// Clears error
  void clearError() {
    emit(state.copyWith(clearError: true));
  }
}
