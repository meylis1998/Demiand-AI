import 'package:demiand_ai/core/di/injection.dart';
import 'package:demiand_ai/features/shop/domain/entities/product.dart';
import 'package:demiand_ai/features/shop/presentation/cubit/shop_cubit.dart';
import 'package:demiand_ai/features/shop/presentation/cubit/shop_state.dart';
import 'package:demiand_ai/features/shop/presentation/widgets/product_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Shop page
class ShopPage extends StatelessWidget {
  /// Creates a ShopPage
  const ShopPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ShopCubit>()..loadShop(),
      child: const _ShopView(),
    );
  }
}

class _ShopView extends StatefulWidget {
  const _ShopView();

  @override
  State<_ShopView> createState() => _ShopViewState();
}

class _ShopViewState extends State<_ShopView> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      context.read<ShopCubit>().loadMore();
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shop'),
        actions: [
          BlocBuilder<ShopCubit, ShopState>(
            buildWhen: (prev, curr) => prev.cart.itemCount != curr.cart.itemCount,
            builder: (context, state) {
              return Badge(
                label: Text(state.cart.itemCount.toString()),
                isLabelVisible: state.cart.isNotEmpty,
                child: IconButton(
                  icon: const Icon(Icons.shopping_cart_outlined),
                  onPressed: () {
                    // TODO: Navigate to cart
                  },
                ),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<ShopCubit, ShopState>(
        builder: (context, state) {
          if (state.status == ShopStatus.loading && state.products.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          return RefreshIndicator(
            onRefresh: () => context.read<ShopCubit>().refresh(),
            child: CustomScrollView(
              controller: _scrollController,
              slivers: [
                // Search bar
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search products...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                  context.read<ShopCubit>().search('');
                                },
                              )
                            : null,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onSubmitted: (value) {
                        context.read<ShopCubit>().search(value);
                      },
                    ),
                  ),
                ),

                // Categories
                SliverToBoxAdapter(
                  child: _CategoryChips(
                    selectedCategory: state.selectedCategory,
                    onCategorySelected: (category) {
                      context.read<ShopCubit>().filterByCategory(category);
                    },
                  ),
                ),

                // Deals of the day
                if (state.dealsOfTheDay.isNotEmpty &&
                    state.selectedCategory == null &&
                    state.searchQuery == null) ...[
                  SliverToBoxAdapter(
                    child: _SectionHeader(
                      title: 'Deals of the Day',
                      icon: Icons.local_fire_department,
                      iconColor: Colors.orange,
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 220,
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        scrollDirection: Axis.horizontal,
                        itemCount: state.dealsOfTheDay.length,
                        itemBuilder: (context, index) {
                          return SizedBox(
                            width: 160,
                            child: ProductCard(
                              product: state.dealsOfTheDay[index],
                              onTap: () {
                                // TODO: Navigate to product detail
                              },
                              onAddToCart: () {
                                context.read<ShopCubit>().addToCart(
                                      state.dealsOfTheDay[index].id,
                                    );
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],

                // Featured products
                if (state.featuredProducts.isNotEmpty &&
                    state.selectedCategory == null &&
                    state.searchQuery == null) ...[
                  SliverToBoxAdapter(
                    child: _SectionHeader(
                      title: 'Featured',
                      icon: Icons.star,
                      iconColor: Colors.amber,
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 220,
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        scrollDirection: Axis.horizontal,
                        itemCount: state.featuredProducts.length,
                        itemBuilder: (context, index) {
                          return SizedBox(
                            width: 160,
                            child: ProductCard(
                              product: state.featuredProducts[index],
                              onTap: () {
                                // TODO: Navigate to product detail
                              },
                              onAddToCart: () {
                                context.read<ShopCubit>().addToCart(
                                      state.featuredProducts[index].id,
                                    );
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],

                // All products
                SliverToBoxAdapter(
                  child: _SectionHeader(
                    title: state.selectedCategory?.displayName ??
                        (state.searchQuery != null
                            ? 'Search Results'
                            : 'All Products'),
                  ),
                ),

                // Products grid
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 0.7,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        if (index >= state.products.length) {
                          return state.status == ShopStatus.loadingMore
                              ? const Center(
                                  child: CircularProgressIndicator(),
                                )
                              : const SizedBox.shrink();
                        }

                        return ProductCard(
                          product: state.products[index],
                          onTap: () {
                            // TODO: Navigate to product detail
                          },
                          onAddToCart: () {
                            context.read<ShopCubit>().addToCart(
                                  state.products[index].id,
                                );
                          },
                        );
                      },
                      childCount: state.products.length +
                          (state.status == ShopStatus.loadingMore ? 1 : 0),
                    ),
                  ),
                ),

                // Empty state
                if (state.products.isEmpty &&
                    state.status == ShopStatus.loaded)
                  const SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.search_off, size: 64),
                          SizedBox(height: 16),
                          Text('No products found'),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _CategoryChips extends StatelessWidget {
  const _CategoryChips({
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  final ProductCategory? selectedCategory;
  final ValueChanged<ProductCategory?> onCategorySelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        children: [
          FilterChip(
            label: const Text('All'),
            selected: selectedCategory == null,
            onSelected: (_) => onCategorySelected(null),
          ),
          const SizedBox(width: 8),
          ...ProductCategory.values.map((category) {
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(category.displayName),
                selected: selectedCategory == category,
                onSelected: (_) => onCategorySelected(category),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    this.icon,
    this.iconColor,
  });

  final String title;
  final IconData? icon;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 20, color: iconColor),
            const SizedBox(width: 8),
          ],
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ],
      ),
    );
  }
}
