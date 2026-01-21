import 'package:demiand_ai/core/di/injection.dart';
import 'package:demiand_ai/core/router/route_names.dart';
import 'package:demiand_ai/features/recipes/domain/entities/recipe.dart';
import 'package:demiand_ai/features/recipes/presentation/bloc/recipe_list_bloc.dart';
import 'package:demiand_ai/features/recipes/presentation/bloc/recipe_list_event.dart';
import 'package:demiand_ai/features/recipes/presentation/bloc/recipe_list_state.dart';
import 'package:demiand_ai/features/recipes/presentation/widgets/recipe_card.dart';
import 'package:demiand_ai/features/recipes/presentation/widgets/recipe_filter_sheet.dart';
import 'package:demiand_ai/shared/presentation/widgets/app_error_widget.dart';
import 'package:demiand_ai/shared/presentation/widgets/loading_indicator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Page displaying list of recipes
class RecipeListPage extends StatelessWidget {
  /// Creates a RecipeListPage
  const RecipeListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<RecipeListBloc>()
        ..add(const RecipeListLoadRequested())
        ..add(const RecipeListTrendingRequested())
        ..add(const RecipeListRecommendationsRequested()),
      child: const _RecipeListView(),
    );
  }
}

class _RecipeListView extends StatefulWidget {
  const _RecipeListView();

  @override
  State<_RecipeListView> createState() => _RecipeListViewState();
}

class _RecipeListViewState extends State<_RecipeListView> {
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
      context.read<RecipeListBloc>().add(const RecipeListLoadMoreRequested());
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
        title: const Text('Recipes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilterSheet(context),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(
            child: BlocBuilder<RecipeListBloc, RecipeListState>(
              builder: (context, state) {
                return switch (state.status) {
                  RecipeListStatus.initial ||
                  RecipeListStatus.loading =>
                    const LoadingIndicator(),
                  RecipeListStatus.error when state.recipes.isEmpty =>
                    AppErrorWidget(
                      message: state.errorMessage ?? 'Failed to load recipes',
                      onRetry: () => context
                          .read<RecipeListBloc>()
                          .add(const RecipeListLoadRequested()),
                    ),
                  _ => _buildContent(state),
                };
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search recipes...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    context
                        .read<RecipeListBloc>()
                        .add(const RecipeListSearchCleared());
                  },
                )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onChanged: (value) {
          if (value.length >= 2) {
            context.read<RecipeListBloc>().add(RecipeListSearchRequested(value));
          }
          setState(() {});
        },
      ),
    );
  }

  Widget _buildContent(RecipeListState state) {
    return RefreshIndicator(
      onRefresh: () async {
        context.read<RecipeListBloc>().add(const RecipeListRefreshRequested());
      },
      child: CustomScrollView(
        controller: _scrollController,
        slivers: [
          // Trending section
          if (state.trendingRecipes.isNotEmpty) ...[
            const SliverToBoxAdapter(
              child: _SectionHeader(title: 'Trending'),
            ),
            SliverToBoxAdapter(
              child: _HorizontalRecipeList(recipes: state.trendingRecipes),
            ),
          ],

          // Recommended section
          if (state.recommendedRecipes.isNotEmpty) ...[
            const SliverToBoxAdapter(
              child: _SectionHeader(title: 'Recommended for You'),
            ),
            SliverToBoxAdapter(
              child: _HorizontalRecipeList(recipes: state.recommendedRecipes),
            ),
          ],

          // All recipes section
          const SliverToBoxAdapter(
            child: _SectionHeader(title: 'All Recipes'),
          ),

          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  if (index >= state.recipes.length) {
                    return state.status == RecipeListStatus.loadingMore
                        ? const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        : const SizedBox.shrink();
                  }

                  final recipe = state.recipes[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: RecipeCard(
                      recipe: recipe,
                      onTap: () => _navigateToDetail(context, recipe.id),
                      onFavoriteToggle: () => context
                          .read<RecipeListBloc>()
                          .add(RecipeListFavoriteToggled(recipe)),
                    ),
                  );
                },
                childCount:
                    state.recipes.length + (state.canLoadMore ? 1 : 0),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToDetail(BuildContext context, String recipeId) {
    context.goNamed(
      RouteNames.recipeDetail,
      pathParameters: {'recipeId': recipeId},
    );
  }

  void _showFilterSheet(BuildContext context) {
    final bloc = context.read<RecipeListBloc>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => RecipeFilterSheet(
        currentFilter: bloc.state.filter,
        currentSort: bloc.state.sort,
        onApply: (filter, sort) {
          bloc.add(RecipeListFilterChanged(filter));
          if (sort != bloc.state.sort) {
            bloc.add(RecipeListSortChanged(sort));
          }
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }
}

class _HorizontalRecipeList extends StatelessWidget {
  const _HorizontalRecipeList({required this.recipes});

  final List<Recipe> recipes;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 200,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: recipes.length,
        itemBuilder: (context, index) {
          final recipe = recipes[index];
          return Padding(
            padding: EdgeInsets.only(right: index < recipes.length - 1 ? 12 : 0),
            child: SizedBox(
              width: 160,
              child: RecipeCard(
                recipe: recipe,
                compact: true,
                onTap: () => context.goNamed(
                  RouteNames.recipeDetail,
                  pathParameters: {'recipeId': recipe.id},
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
