import 'package:demiand_ai/features/demigram/domain/entities/post.dart';
import 'package:equatable/equatable.dart';

/// State for the feed
class FeedState extends Equatable {
  /// Creates a FeedState
  const FeedState({
    this.posts = const [],
    this.trendingTags = const [],
    this.status = FeedStatus.initial,
    this.error,
    this.currentPage = 1,
    this.hasReachedEnd = false,
  });

  /// List of posts
  final List<Post> posts;

  /// Trending tags
  final List<String> trendingTags;

  /// Current status
  final FeedStatus status;

  /// Error message
  final String? error;

  /// Current page for pagination
  final int currentPage;

  /// Whether all posts have been loaded
  final bool hasReachedEnd;

  /// Whether loading
  bool get isLoading => status == FeedStatus.loading;

  /// Whether loading more
  bool get isLoadingMore => status == FeedStatus.loadingMore;

  /// Creates a copy with updated fields
  FeedState copyWith({
    List<Post>? posts,
    List<String>? trendingTags,
    FeedStatus? status,
    String? error,
    int? currentPage,
    bool? hasReachedEnd,
    bool clearError = false,
  }) {
    return FeedState(
      posts: posts ?? this.posts,
      trendingTags: trendingTags ?? this.trendingTags,
      status: status ?? this.status,
      error: clearError ? null : error ?? this.error,
      currentPage: currentPage ?? this.currentPage,
      hasReachedEnd: hasReachedEnd ?? this.hasReachedEnd,
    );
  }

  @override
  List<Object?> get props => [
        posts,
        trendingTags,
        status,
        error,
        currentPage,
        hasReachedEnd,
      ];
}

/// Status of the feed
enum FeedStatus {
  /// Initial state
  initial,

  /// Loading posts
  loading,

  /// Loading more posts
  loadingMore,

  /// Posts loaded
  loaded,

  /// Error occurred
  error,
}
