import 'package:demiand_ai/features/demigram/domain/entities/post.dart';
import 'package:demiand_ai/features/demigram/domain/usecases/feed_usecases.dart';
import 'package:demiand_ai/features/demigram/domain/usecases/post_usecases.dart';
import 'package:demiand_ai/features/demigram/domain/usecases/social_usecases.dart';
import 'package:demiand_ai/features/demigram/presentation/cubit/feed_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Cubit for managing the feed
class FeedCubit extends Cubit<FeedState> {
  /// Creates a FeedCubit
  FeedCubit({
    required GetFeedUseCase getFeedUseCase,
    required TogglePostLikeUseCase togglePostLikeUseCase,
    required TogglePostSaveUseCase togglePostSaveUseCase,
    required GetTrendingTagsUseCase getTrendingTagsUseCase,
  })  : _getFeedUseCase = getFeedUseCase,
        _togglePostLikeUseCase = togglePostLikeUseCase,
        _togglePostSaveUseCase = togglePostSaveUseCase,
        _getTrendingTagsUseCase = getTrendingTagsUseCase,
        super(const FeedState());

  final GetFeedUseCase _getFeedUseCase;
  final TogglePostLikeUseCase _togglePostLikeUseCase;
  final TogglePostSaveUseCase _togglePostSaveUseCase;
  final GetTrendingTagsUseCase _getTrendingTagsUseCase;

  static const _pageSize = 20;

  /// Loads the feed
  Future<void> loadFeed() async {
    emit(state.copyWith(status: FeedStatus.loading));

    final result = await _getFeedUseCase(page: 1, limit: _pageSize);

    result.fold(
      (failure) => emit(state.copyWith(
        status: FeedStatus.error,
        error: failure.message,
      )),
      (posts) => emit(state.copyWith(
        status: FeedStatus.loaded,
        posts: posts,
        currentPage: 1,
        hasReachedEnd: posts.length < _pageSize,
      )),
    );

    // Also load trending tags
    _loadTrendingTags();
  }

  /// Loads more posts
  Future<void> loadMore() async {
    if (state.isLoading || state.isLoadingMore || state.hasReachedEnd) return;

    emit(state.copyWith(status: FeedStatus.loadingMore));

    final nextPage = state.currentPage + 1;
    final result = await _getFeedUseCase(page: nextPage, limit: _pageSize);

    result.fold(
      (failure) => emit(state.copyWith(
        status: FeedStatus.loaded,
        error: failure.message,
      )),
      (posts) => emit(state.copyWith(
        status: FeedStatus.loaded,
        posts: [...state.posts, ...posts],
        currentPage: nextPage,
        hasReachedEnd: posts.length < _pageSize,
      )),
    );
  }

  /// Refreshes the feed
  Future<void> refreshFeed() async {
    await loadFeed();
  }

  /// Toggles like on a post
  Future<void> toggleLike(Post post) async {
    // Optimistic update
    final updatedPost = post.copyWith(
      isLiked: !post.isLiked,
      likesCount: post.isLiked ? post.likesCount - 1 : post.likesCount + 1,
    );
    _updatePostInList(updatedPost);

    final result = await _togglePostLikeUseCase(post);

    result.fold(
      (failure) {
        // Revert on failure
        _updatePostInList(post);
        emit(state.copyWith(error: failure.message));
      },
      (updated) => _updatePostInList(updated),
    );
  }

  /// Toggles save on a post
  Future<void> toggleSave(Post post) async {
    // Optimistic update
    final updatedPost = post.copyWith(isSaved: !post.isSaved);
    _updatePostInList(updatedPost);

    final result = await _togglePostSaveUseCase(post);

    result.fold(
      (failure) {
        // Revert on failure
        _updatePostInList(post);
        emit(state.copyWith(error: failure.message));
      },
      (updated) => _updatePostInList(updated),
    );
  }

  void _updatePostInList(Post post) {
    final posts = state.posts.map((p) => p.id == post.id ? post : p).toList();
    emit(state.copyWith(posts: posts));
  }

  Future<void> _loadTrendingTags() async {
    final result = await _getTrendingTagsUseCase();
    result.fold(
      (_) {}, // Ignore errors for trending tags
      (tags) => emit(state.copyWith(trendingTags: tags)),
    );
  }

  /// Clears error
  void clearError() {
    emit(state.copyWith(clearError: true));
  }
}
