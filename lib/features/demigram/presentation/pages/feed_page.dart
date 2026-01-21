import 'package:demiand_ai/core/di/injection.dart';
import 'package:demiand_ai/features/demigram/presentation/cubit/feed_cubit.dart';
import 'package:demiand_ai/features/demigram/presentation/cubit/feed_state.dart';
import 'package:demiand_ai/features/demigram/presentation/widgets/post_card.dart';
import 'package:demiand_ai/features/demigram/presentation/widgets/trending_tags.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Feed page for Demigram
class FeedPage extends StatelessWidget {
  /// Creates a FeedPage
  const FeedPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<FeedCubit>()..loadFeed(),
      child: const _FeedView(),
    );
  }
}

class _FeedView extends StatefulWidget {
  const _FeedView();

  @override
  State<_FeedView> createState() => _FeedViewState();
}

class _FeedViewState extends State<_FeedView> {
  final _scrollController = ScrollController();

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
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      context.read<FeedCubit>().loadMore();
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
        title: const Text('Demigram'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // TODO: Navigate to search
            },
          ),
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              // TODO: Navigate to notifications
            },
          ),
        ],
      ),
      body: BlocBuilder<FeedCubit, FeedState>(
        builder: (context, state) {
          if (state.status == FeedStatus.loading && state.posts.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.status == FeedStatus.error && state.posts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Failed to load feed',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => context.read<FeedCubit>().loadFeed(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => context.read<FeedCubit>().refreshFeed(),
            child: CustomScrollView(
              controller: _scrollController,
              slivers: [
                // Trending tags
                if (state.trendingTags.isNotEmpty)
                  SliverToBoxAdapter(
                    child: TrendingTags(
                      tags: state.trendingTags,
                      onTagTap: (tag) {
                        // TODO: Navigate to tag page
                      },
                    ),
                  ),

                // Posts
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      if (index >= state.posts.length) {
                        return state.isLoadingMore
                            ? const Padding(
                                padding: EdgeInsets.all(16),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              )
                            : const SizedBox.shrink();
                      }

                      final post = state.posts[index];
                      return PostCard(
                        post: post,
                        onLikeTap: () =>
                            context.read<FeedCubit>().toggleLike(post),
                        onSaveTap: () =>
                            context.read<FeedCubit>().toggleSave(post),
                        onCommentTap: () {
                          // TODO: Navigate to comments
                        },
                        onShareTap: () {
                          // TODO: Share post
                        },
                        onUserTap: () {
                          // TODO: Navigate to user profile
                        },
                      );
                    },
                    childCount: state.posts.length + (state.isLoadingMore ? 1 : 0),
                  ),
                ),

                // End of feed
                if (state.hasReachedEnd && state.posts.isNotEmpty)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(
                        child: Text("You're all caught up!"),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Navigate to create post
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
