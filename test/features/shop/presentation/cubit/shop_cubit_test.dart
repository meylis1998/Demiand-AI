import 'package:bloc_test/bloc_test.dart';
import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/shop/domain/entities/cart.dart';
import 'package:demiand_ai/features/shop/domain/entities/product.dart';
import 'package:demiand_ai/features/shop/domain/usecases/cart_usecases.dart';
import 'package:demiand_ai/features/shop/domain/usecases/product_usecases.dart';
import 'package:demiand_ai/features/shop/presentation/cubit/shop_cubit.dart';
import 'package:demiand_ai/features/shop/presentation/cubit/shop_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockGetProductsUseCase extends Mock implements GetProductsUseCase {}

class MockGetFeaturedProductsUseCase extends Mock
    implements GetFeaturedProductsUseCase {}

class MockGetDealsOfTheDayUseCase extends Mock
    implements GetDealsOfTheDayUseCase {}

class MockGetCartUseCase extends Mock implements GetCartUseCase {}

class MockAddToCartUseCase extends Mock implements AddToCartUseCase {}

class MockUpdateCartItemUseCase extends Mock implements UpdateCartItemUseCase {}

class MockRemoveFromCartUseCase extends Mock implements RemoveFromCartUseCase {}

void main() {
  late MockGetProductsUseCase mockGetProductsUseCase;
  late MockGetFeaturedProductsUseCase mockGetFeaturedProductsUseCase;
  late MockGetDealsOfTheDayUseCase mockGetDealsOfTheDayUseCase;
  late MockGetCartUseCase mockGetCartUseCase;
  late MockAddToCartUseCase mockAddToCartUseCase;
  late MockUpdateCartItemUseCase mockUpdateCartItemUseCase;
  late MockRemoveFromCartUseCase mockRemoveFromCartUseCase;

  setUp(() {
    mockGetProductsUseCase = MockGetProductsUseCase();
    mockGetFeaturedProductsUseCase = MockGetFeaturedProductsUseCase();
    mockGetDealsOfTheDayUseCase = MockGetDealsOfTheDayUseCase();
    mockGetCartUseCase = MockGetCartUseCase();
    mockAddToCartUseCase = MockAddToCartUseCase();
    mockUpdateCartItemUseCase = MockUpdateCartItemUseCase();
    mockRemoveFromCartUseCase = MockRemoveFromCartUseCase();
  });

  ShopCubit buildCubit() {
    return ShopCubit(
      getProductsUseCase: mockGetProductsUseCase,
      getFeaturedProductsUseCase: mockGetFeaturedProductsUseCase,
      getDealsOfTheDayUseCase: mockGetDealsOfTheDayUseCase,
      getCartUseCase: mockGetCartUseCase,
      addToCartUseCase: mockAddToCartUseCase,
      updateCartItemUseCase: mockUpdateCartItemUseCase,
      removeFromCartUseCase: mockRemoveFromCartUseCase,
    );
  }

  const tProduct1 = Product(
    id: 'product-1',
    name: 'Smart Oven',
    description: 'High-tech oven',
    price: 299.99,
    category: ProductCategory.appliances,
    images: ['https://example.com/oven.jpg'],
    rating: 4.5,
    reviewsCount: 100,
    inStock: true,
  );

  const tProduct2 = Product(
    id: 'product-2',
    name: 'Chef Knife',
    description: 'Professional knife',
    price: 79.99,
    category: ProductCategory.cookware,
    images: ['https://example.com/knife.jpg'],
    rating: 4.8,
    reviewsCount: 250,
    inStock: true,
  );

  const tProducts = <Product>[tProduct1, tProduct2];

  const tFeaturedProducts = <Product>[
    Product(
      id: 'featured-1',
      name: 'Featured Blender',
      description: 'Top blender',
      price: 149.99,
      category: ProductCategory.appliances,
      images: ['https://example.com/blender.jpg'],
      rating: 4.7,
      reviewsCount: 80,
      inStock: true,
    ),
  ];

  const tDealsOfTheDay = <Product>[
    Product(
      id: 'deal-1',
      name: 'Deal Item',
      description: 'Great deal',
      price: 49.99,
      originalPrice: 99.99,
      category: ProductCategory.ingredients,
      images: ['https://example.com/deal.jpg'],
      rating: 4.0,
      reviewsCount: 50,
      inStock: true,
    ),
  ];

  const tCartItem = CartItem(
    product: tProduct1,
    quantity: 1,
  );

  const tCart = Cart(
    items: [tCartItem],
  );

  group('ShopCubit', () {
    test('initial state is correct', () {
      expect(buildCubit().state, const ShopState());
    });

    group('loadShop', () {
      blocTest<ShopCubit, ShopState>(
        'emits loading then loaded when loadShop succeeds',
        build: () {
          when(() => mockGetProductsUseCase(
                category: any(named: 'category'),
                searchQuery: any(named: 'searchQuery'),
                page: any(named: 'page'),
                limit: any(named: 'limit'),
              )).thenAnswer((_) async => const Right(tProducts));
          when(() => mockGetFeaturedProductsUseCase())
              .thenAnswer((_) async => const Right(tFeaturedProducts));
          when(() => mockGetDealsOfTheDayUseCase())
              .thenAnswer((_) async => const Right(tDealsOfTheDay));
          when(() => mockGetCartUseCase())
              .thenAnswer((_) async => const Right(tCart));
          return buildCubit();
        },
        act: (cubit) => cubit.loadShop(),
        verify: (cubit) {
          // Final state should have all data loaded
          expect(cubit.state.status, ShopStatus.loaded);
          expect(cubit.state.products, tProducts);
          expect(cubit.state.featuredProducts, tFeaturedProducts);
          expect(cubit.state.dealsOfTheDay, tDealsOfTheDay);
          expect(cubit.state.cart, tCart);
        },
      );

      blocTest<ShopCubit, ShopState>(
        'sets error when products loading fails',
        build: () {
          when(() => mockGetProductsUseCase(
                    category: any(named: 'category'),
                    searchQuery: any(named: 'searchQuery'),
                    page: any(named: 'page'),
                    limit: any(named: 'limit'),
                  ))
              .thenAnswer(
                  (_) async => const Left(ServerFailure('Products load failed')));
          when(() => mockGetFeaturedProductsUseCase())
              .thenAnswer((_) async => const Right(tFeaturedProducts));
          when(() => mockGetDealsOfTheDayUseCase())
              .thenAnswer((_) async => const Right(tDealsOfTheDay));
          when(() => mockGetCartUseCase())
              .thenAnswer((_) async => const Right(tCart));
          return buildCubit();
        },
        act: (cubit) => cubit.loadShop(),
        verify: (cubit) {
          expect(cubit.state.status, ShopStatus.loaded);
          expect(cubit.state.error, 'Products load failed');
        },
      );
    });

    group('loadMore', () {
      blocTest<ShopCubit, ShopState>(
        'does nothing when already loading',
        build: () => buildCubit(),
        seed: () => const ShopState(status: ShopStatus.loading),
        act: (cubit) => cubit.loadMore(),
        expect: () => [],
      );

      blocTest<ShopCubit, ShopState>(
        'does nothing when hasReachedEnd',
        build: () => buildCubit(),
        seed: () => const ShopState(hasReachedEnd: true),
        act: (cubit) => cubit.loadMore(),
        expect: () => [],
      );

      blocTest<ShopCubit, ShopState>(
        'emits [loadingMore, loaded with appended products] when loadMore succeeds',
        build: () {
          const newProducts = <Product>[
            Product(
              id: 'product-3',
              name: 'New Product',
              description: 'New item',
              price: 39.99,
              category: ProductCategory.ingredients,
              images: ['https://example.com/new.jpg'],
              rating: 4.0,
              reviewsCount: 20,
              inStock: true,
            ),
          ];
          when(() => mockGetProductsUseCase(
                category: any(named: 'category'),
                searchQuery: any(named: 'searchQuery'),
                page: any(named: 'page'),
                limit: any(named: 'limit'),
              )).thenAnswer((_) async => const Right(newProducts));
          return buildCubit();
        },
        seed: () => const ShopState(
          status: ShopStatus.loaded,
          products: tProducts,
          currentPage: 1,
        ),
        act: (cubit) => cubit.loadMore(),
        expect: () => [
          const ShopState(
            status: ShopStatus.loadingMore,
            products: tProducts,
            currentPage: 1,
          ),
          isA<ShopState>()
              .having((s) => s.status, 'status', ShopStatus.loaded)
              .having((s) => s.products.length, 'products.length', 3)
              .having((s) => s.currentPage, 'currentPage', 2)
              .having((s) => s.hasReachedEnd, 'hasReachedEnd', true),
        ],
        verify: (_) {
          verify(() => mockGetProductsUseCase(
                category: null,
                searchQuery: null,
                page: 2,
                limit: 20,
              )).called(1);
        },
      );

      blocTest<ShopCubit, ShopState>(
        'sets error but keeps loaded status when loadMore fails',
        build: () {
          when(() => mockGetProductsUseCase(
                    category: any(named: 'category'),
                    searchQuery: any(named: 'searchQuery'),
                    page: any(named: 'page'),
                    limit: any(named: 'limit'),
                  ))
              .thenAnswer(
                  (_) async => const Left(ServerFailure('Load more failed')));
          return buildCubit();
        },
        seed: () => const ShopState(
          status: ShopStatus.loaded,
          products: tProducts,
          currentPage: 1,
        ),
        act: (cubit) => cubit.loadMore(),
        expect: () => [
          const ShopState(
            status: ShopStatus.loadingMore,
            products: tProducts,
            currentPage: 1,
          ),
          const ShopState(
            status: ShopStatus.loaded,
            products: tProducts,
            currentPage: 1,
            error: 'Load more failed',
          ),
        ],
      );
    });

    group('filterByCategory', () {
      blocTest<ShopCubit, ShopState>(
        'filters products by category',
        build: () {
          when(() => mockGetProductsUseCase(
                category: any(named: 'category'),
                searchQuery: any(named: 'searchQuery'),
                page: any(named: 'page'),
                limit: any(named: 'limit'),
              )).thenAnswer((_) async => const Right([tProduct1]));
          return buildCubit();
        },
        act: (cubit) => cubit.filterByCategory(ProductCategory.appliances),
        expect: () => [
          const ShopState(
            selectedCategory: ProductCategory.appliances,
            status: ShopStatus.loading,
          ),
          isA<ShopState>()
              .having((s) => s.products.length, 'products.length', 1),
          isA<ShopState>().having((s) => s.status, 'status', ShopStatus.loaded),
        ],
        verify: (_) {
          verify(() => mockGetProductsUseCase(
                category: ProductCategory.appliances,
                searchQuery: null,
                page: 1,
                limit: 20,
              )).called(1);
        },
      );

      blocTest<ShopCubit, ShopState>(
        'clears category filter when null is passed',
        build: () {
          when(() => mockGetProductsUseCase(
                category: any(named: 'category'),
                searchQuery: any(named: 'searchQuery'),
                page: any(named: 'page'),
                limit: any(named: 'limit'),
              )).thenAnswer((_) async => const Right(tProducts));
          return buildCubit();
        },
        seed: () => const ShopState(selectedCategory: ProductCategory.cookware),
        act: (cubit) => cubit.filterByCategory(null),
        expect: () => [
          const ShopState(status: ShopStatus.loading),
          isA<ShopState>(),
          isA<ShopState>()
              .having((s) => s.status, 'status', ShopStatus.loaded)
              .having((s) => s.selectedCategory, 'selectedCategory', isNull),
        ],
      );
    });

    group('search', () {
      blocTest<ShopCubit, ShopState>(
        'searches products by query',
        build: () {
          when(() => mockGetProductsUseCase(
                category: any(named: 'category'),
                searchQuery: any(named: 'searchQuery'),
                page: any(named: 'page'),
                limit: any(named: 'limit'),
              )).thenAnswer((_) async => const Right([tProduct1]));
          return buildCubit();
        },
        act: (cubit) => cubit.search('oven'),
        expect: () => [
          const ShopState(
            searchQuery: 'oven',
            status: ShopStatus.loading,
          ),
          isA<ShopState>()
              .having((s) => s.products.length, 'products.length', 1),
          isA<ShopState>().having((s) => s.status, 'status', ShopStatus.loaded),
        ],
        verify: (_) {
          verify(() => mockGetProductsUseCase(
                category: null,
                searchQuery: 'oven',
                page: 1,
                limit: 20,
              )).called(1);
        },
      );

      blocTest<ShopCubit, ShopState>(
        'clears search query when empty string is passed',
        build: () {
          when(() => mockGetProductsUseCase(
                category: any(named: 'category'),
                searchQuery: any(named: 'searchQuery'),
                page: any(named: 'page'),
                limit: any(named: 'limit'),
              )).thenAnswer((_) async => const Right(tProducts));
          return buildCubit();
        },
        seed: () => const ShopState(searchQuery: 'oven'),
        act: (cubit) => cubit.search(''),
        expect: () => [
          const ShopState(status: ShopStatus.loading),
          isA<ShopState>(),
          isA<ShopState>()
              .having((s) => s.status, 'status', ShopStatus.loaded)
              .having((s) => s.searchQuery, 'searchQuery', isNull),
        ],
      );
    });

    group('addToCart', () {
      blocTest<ShopCubit, ShopState>(
        'adds product to cart successfully',
        build: () {
          when(() => mockAddToCartUseCase(
                productId: any(named: 'productId'),
                quantity: any(named: 'quantity'),
              )).thenAnswer((_) async => const Right(tCart));
          return buildCubit();
        },
        act: (cubit) => cubit.addToCart('product-1', quantity: 2),
        expect: () => [
          const ShopState(cart: tCart),
        ],
        verify: (_) {
          verify(() => mockAddToCartUseCase(
                productId: 'product-1',
                quantity: 2,
              )).called(1);
        },
      );

      blocTest<ShopCubit, ShopState>(
        'emits error when addToCart fails',
        build: () {
          when(() => mockAddToCartUseCase(
                    productId: any(named: 'productId'),
                    quantity: any(named: 'quantity'),
                  ))
              .thenAnswer(
                  (_) async => const Left(ServerFailure('Add to cart failed')));
          return buildCubit();
        },
        act: (cubit) => cubit.addToCart('product-1'),
        expect: () => [
          const ShopState(error: 'Add to cart failed'),
        ],
      );
    });

    group('updateCartItemQuantity', () {
      const tUpdatedCart = Cart(
        items: [
          CartItem(product: tProduct1, quantity: 3),
        ],
      );

      blocTest<ShopCubit, ShopState>(
        'updates cart item quantity successfully',
        build: () {
          when(() => mockUpdateCartItemUseCase(
                productId: any(named: 'productId'),
                quantity: any(named: 'quantity'),
              )).thenAnswer((_) async => const Right(tUpdatedCart));
          return buildCubit();
        },
        seed: () => const ShopState(cart: tCart),
        act: (cubit) => cubit.updateCartItemQuantity('product-1', 3),
        expect: () => [
          const ShopState(cart: tUpdatedCart),
        ],
        verify: (_) {
          verify(() => mockUpdateCartItemUseCase(
                productId: 'product-1',
                quantity: 3,
              )).called(1);
        },
      );

      blocTest<ShopCubit, ShopState>(
        'emits error when updateCartItemQuantity fails',
        build: () {
          when(() => mockUpdateCartItemUseCase(
                    productId: any(named: 'productId'),
                    quantity: any(named: 'quantity'),
                  ))
              .thenAnswer(
                  (_) async => const Left(ServerFailure('Update failed')));
          return buildCubit();
        },
        seed: () => const ShopState(cart: tCart),
        act: (cubit) => cubit.updateCartItemQuantity('product-1', 3),
        expect: () => [
          const ShopState(cart: tCart, error: 'Update failed'),
        ],
      );
    });

    group('removeFromCart', () {
      const tEmptyCart = Cart(items: []);

      blocTest<ShopCubit, ShopState>(
        'removes product from cart successfully',
        build: () {
          when(() => mockRemoveFromCartUseCase(any()))
              .thenAnswer((_) async => const Right(tEmptyCart));
          return buildCubit();
        },
        seed: () => const ShopState(cart: tCart),
        act: (cubit) => cubit.removeFromCart('product-1'),
        expect: () => [
          const ShopState(cart: tEmptyCart),
        ],
        verify: (_) {
          verify(() => mockRemoveFromCartUseCase('product-1')).called(1);
        },
      );

      blocTest<ShopCubit, ShopState>(
        'emits error when removeFromCart fails',
        build: () {
          when(() => mockRemoveFromCartUseCase(any())).thenAnswer(
              (_) async => const Left(ServerFailure('Remove failed')));
          return buildCubit();
        },
        seed: () => const ShopState(cart: tCart),
        act: (cubit) => cubit.removeFromCart('product-1'),
        expect: () => [
          const ShopState(cart: tCart, error: 'Remove failed'),
        ],
      );
    });

    group('refresh', () {
      blocTest<ShopCubit, ShopState>(
        'calls loadShop',
        build: () {
          when(() => mockGetProductsUseCase(
                category: any(named: 'category'),
                searchQuery: any(named: 'searchQuery'),
                page: any(named: 'page'),
                limit: any(named: 'limit'),
              )).thenAnswer((_) async => const Right(tProducts));
          when(() => mockGetFeaturedProductsUseCase())
              .thenAnswer((_) async => const Right(tFeaturedProducts));
          when(() => mockGetDealsOfTheDayUseCase())
              .thenAnswer((_) async => const Right(tDealsOfTheDay));
          when(() => mockGetCartUseCase())
              .thenAnswer((_) async => const Right(tCart));
          return buildCubit();
        },
        act: (cubit) => cubit.refresh(),
        verify: (cubit) {
          expect(cubit.state.status, ShopStatus.loaded);
          expect(cubit.state.products, tProducts);
        },
      );
    });

    group('clearError', () {
      blocTest<ShopCubit, ShopState>(
        'clears error message',
        build: () => buildCubit(),
        seed: () => const ShopState(error: 'Some error'),
        act: (cubit) => cubit.clearError(),
        expect: () => [
          const ShopState(error: null),
        ],
      );
    });
  });

  group('ShopState', () {
    test('initial state has correct properties', () {
      const state = ShopState();
      expect(state.products, isEmpty);
      expect(state.featuredProducts, isEmpty);
      expect(state.dealsOfTheDay, isEmpty);
      expect(state.cart, const Cart());
      expect(state.status, ShopStatus.initial);
      expect(state.error, isNull);
      expect(state.selectedCategory, isNull);
      expect(state.searchQuery, isNull);
      expect(state.currentPage, 1);
      expect(state.hasReachedEnd, false);
    });

    test('isLoading returns true when loading', () {
      const state = ShopState(status: ShopStatus.loading);
      expect(state.isLoading, true);
    });

    test('supports value equality', () {
      const state1 = ShopState(products: tProducts);
      const state2 = ShopState(products: tProducts);
      expect(state1, state2);
    });

    test('copyWith clears category correctly', () {
      const state = ShopState(selectedCategory: ProductCategory.cookware);
      final newState = state.copyWith(clearCategory: true);
      expect(newState.selectedCategory, isNull);
    });

    test('copyWith clears searchQuery correctly', () {
      const state = ShopState(searchQuery: 'query');
      final newState = state.copyWith(clearSearchQuery: true);
      expect(newState.searchQuery, isNull);
    });
  });
}
