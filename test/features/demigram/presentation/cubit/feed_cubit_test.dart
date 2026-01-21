import 'package:bloc_test/bloc_test.dart';
import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/demigram/domain/entities/post.dart';
import 'package:demiand_ai/features/demigram/domain/usecases/feed_usecases.dart';
import 'package:demiand_ai/features/demigram/domain/usecases/post_usecases.dart';
import 'package:demiand_ai/features/demigram/domain/usecases/social_usecases.dart';
import 'package:demiand_ai/features/demigram/presentation/cubit/feed_cubit.dart';
import 'package:demiand_ai/features/demigram/presentation/cubit/feed_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockGetFeedUseCase extends Mock implements GetFeedUseCase {}

class MockTogglePostLikeUseCase extends Mock implements TogglePostLikeUseCase {}

class MockTogglePostSaveUseCase extends Mock implements TogglePostSaveUseCase {}

class MockGetTrendingTagsUseCase extends Mock
    implements GetTrendingTagsUseCase {}

void main() {
  late MockGetFeedUseCase mockGetFeedUseCase;
  late MockTogglePostLikeUseCase mockTogglePostLikeUseCase;
  late MockTogglePostSaveUseCase mockTogglePostSaveUseCase;
  late MockGetTrendingTagsUseCase mockGetTrendingTagsUseCase;

  setUp(() {
    mockGetFeedUseCase = MockGetFeedUseCase();
    mockTogglePostLikeUseCase = MockTogglePostLikeUseCase();
    mockTogglePostSaveUseCase = MockTogglePostSaveUseCase();
    mockGetTrendingTagsUseCase = MockGetTrendingTagsUseCase();
  });

  setUpAll(() {
    registerFallbackValue(Post(
      id: 'test',
      authorId: 'author',
      authorName: 'Author',
      content: 'Content',
      createdAt: DateTime.now(),
      likesCount: 0,
      commentsCount: 0,
      isLiked: false,
      isSaved: false,
    ));
  });

  FeedCubit buildCubit() {
    return FeedCubit(
      getFeedUseCase: mockGetFeedUseCase,
      togglePostLikeUseCase: mockTogglePostLikeUseCase,
      togglePostSaveUseCase: mockTogglePostSaveUseCase,
      getTrendingTagsUseCase: mockGetTrendingTagsUseCase,
    );
  }

  final tPosts = [
    Post(
      id: 'post-1',
      authorId: 'user-1',
      authorName: 'John Doe',
      content: 'Delicious recipe!',
      createdAt: DateTime(2024, 1, 1),
      likesCount: 10,
      commentsCount: 5,
      isLiked: false,
      isSaved: false,
    ),
    Post(
      id: 'post-2',
      authorId: 'user-2',
      authorName: 'Jane Smith',
      content: 'Great cooking tips!',
      createdAt: DateTime(2024, 1, 2),
      likesCount: 20,
      commentsCount: 8,
      isLiked: true,
      isSaved: true,
    ),
  ];

  const tTrendingTags = ['#cooking', '#recipe', '#healthy'];

  group('FeedCubit', () {
    test('initial state is correct', () {
      expect(buildCubit().state, const FeedState());
    });

    group('loadFeed', () {
      blocTest<FeedCubit, FeedState>(
        'emits [loading, loaded] when loadFeed succeeds',
        build: () {
          when(() => mockGetFeedUseCase(page: any(named: 'page'), limit: any(named: 'limit')))
              .thenAnswer((_) async => Right(tPosts));
          when(() => mockGetTrendingTagsUseCase())
              .thenAnswer((_) async => const Right(tTrendingTags));
          return buildCubit();
        },
        act: (cubit) => cubit.loadFeed(),
        expect: () => [
          const FeedState(status: FeedStatus.loading),
          FeedState(
            status: FeedStatus.loaded,
            posts: tPosts,
            currentPage: 1,
            hasReachedEnd: true,
          ),
          FeedState(
            status: FeedStatus.loaded,
            posts: tPosts,
            currentPage: 1,
            hasReachedEnd: true,
            trendingTags: tTrendingTags,
          ),
        ],
        verify: (_) {
          verify(() => mockGetFeedUseCase(page: 1, limit: 20)).called(1);
        },
      );

      blocTest<FeedCubit, FeedState>(
        'emits [loading, error] when loadFeed fails',
        build: () {
          when(() => mockGetFeedUseCase(page: any(named: 'page'), limit: any(named: 'limit')))
              .thenAnswer((_) async => const Left(ServerFailure('Feed load failed')));
          when(() => mockGetTrendingTagsUseCase())
              .thenAnswer((_) async => const Right(tTrendingTags));
          return buildCubit();
        },
        act: (cubit) => cubit.loadFeed(),
        expect: () => [
          const FeedState(status: FeedStatus.loading),
          const FeedState(
            status: FeedStatus.error,
            error: 'Feed load failed',
          ),
          isA<FeedState>()
              .having((s) => s.trendingTags, 'trendingTags', tTrendingTags),
        ],
      );

      blocTest<FeedCubit, FeedState>(
        'sets hasReachedEnd to false when more posts available',
        build: () {
          final manyPosts = List.generate(
            20,
            (i) => Post(
              id: 'post-$i',
              authorId: 'user-1',
              authorName: 'Author',
              content: 'Post $i',
              createdAt: DateTime.now(),
              likesCount: 0,
              commentsCount: 0,
              isLiked: false,
              isSaved: false,
            ),
          );
          when(() => mockGetFeedUseCase(page: any(named: 'page'), limit: any(named: 'limit')))
              .thenAnswer((_) async => Right(manyPosts));
          when(() => mockGetTrendingTagsUseCase())
              .thenAnswer((_) async => const Right([]));
          return buildCubit();
        },
        act: (cubit) => cubit.loadFeed(),
        expect: () => [
          const FeedState(status: FeedStatus.loading),
          isA<FeedState>()
              .having((s) => s.status, 'status', FeedStatus.loaded)
              .having((s) => s.posts.length, 'posts.length', 20)
              .having((s) => s.hasReachedEnd, 'hasReachedEnd', false),
        ],
      );
    });

    group('loadMore', () {
      blocTest<FeedCubit, FeedState>(
        'does nothing when already loading',
        build: () => buildCubit(),
        seed: () => const FeedState(status: FeedStatus.loading),
        act: (cubit) => cubit.loadMore(),
        expect: () => [],
      );

      blocTest<FeedCubit, FeedState>(
        'does nothing when loadingMore',
        build: () => buildCubit(),
        seed: () => const FeedState(status: FeedStatus.loadingMore),
        act: (cubit) => cubit.loadMore(),
        expect: () => [],
      );

      blocTest<FeedCubit, FeedState>(
        'does nothing when hasReachedEnd',
        build: () => buildCubit(),
        seed: () => const FeedState(hasReachedEnd: true),
        act: (cubit) => cubit.loadMore(),
        expect: () => [],
      );

      blocTest<FeedCubit, FeedState>(
        'emits [loadingMore, loaded with appended posts] when loadMore succeeds',
        build: () {
          final newPosts = [
            Post(
              id: 'post-3',
              authorId: 'user-3',
              authorName: 'New Author',
              content: 'New post',
              createdAt: DateTime.now(),
              likesCount: 0,
              commentsCount: 0,
              isLiked: false,
              isSaved: false,
            ),
          ];
          when(() => mockGetFeedUseCase(page: any(named: 'page'), limit: any(named: 'limit')))
              .thenAnswer((_) async => Right(newPosts));
          return buildCubit();
        },
        seed: () => FeedState(
          status: FeedStatus.loaded,
          posts: tPosts,
          currentPage: 1,
        ),
        act: (cubit) => cubit.loadMore(),
        expect: () => [
          FeedState(
            status: FeedStatus.loadingMore,
            posts: tPosts,
            currentPage: 1,
          ),
          isA<FeedState>()
              .having((s) => s.status, 'status', FeedStatus.loaded)
              .having((s) => s.posts.length, 'posts.length', 3)
              .having((s) => s.currentPage, 'currentPage', 2)
              .having((s) => s.hasReachedEnd, 'hasReachedEnd', true),
        ],
        verify: (_) {
          verify(() => mockGetFeedUseCase(page: 2, limit: 20)).called(1);
        },
      );

      blocTest<FeedCubit, FeedState>(
        'sets error but keeps loaded status when loadMore fails',
        build: () {
          when(() => mockGetFeedUseCase(page: any(named: 'page'), limit: any(named: 'limit')))
              .thenAnswer((_) async => const Left(ServerFailure('Load more failed')));
          return buildCubit();
        },
        seed: () => FeedState(
          status: FeedStatus.loaded,
          posts: tPosts,
          currentPage: 1,
        ),
        act: (cubit) => cubit.loadMore(),
        expect: () => [
          FeedState(
            status: FeedStatus.loadingMore,
            posts: tPosts,
            currentPage: 1,
          ),
          FeedState(
            status: FeedStatus.loaded,
            posts: tPosts,
            currentPage: 1,
            error: 'Load more failed',
          ),
        ],
      );
    });

    group('refreshFeed', () {
      blocTest<FeedCubit, FeedState>(
        'calls loadFeed',
        build: () {
          when(() => mockGetFeedUseCase(page: any(named: 'page'), limit: any(named: 'limit')))
              .thenAnswer((_) async => Right(tPosts));
          when(() => mockGetTrendingTagsUseCase())
              .thenAnswer((_) async => const Right(tTrendingTags));
          return buildCubit();
        },
        act: (cubit) => cubit.refreshFeed(),
        expect: () => [
          const FeedState(status: FeedStatus.loading),
          isA<FeedState>(),
          isA<FeedState>(),
        ],
      );
    });

    group('toggleLike', () {
      final tPost = tPosts[0];
      final tLikedPost = tPost.copyWith(isLiked: true, likesCount: 11);

      blocTest<FeedCubit, FeedState>(
        'performs optimistic update then confirms with server result',
        build: () {
          when(() => mockTogglePostLikeUseCase(any()))
              .thenAnswer((_) async => Right(tLikedPost));
          return buildCubit();
        },
        seed: () => FeedState(posts: tPosts),
        act: (cubit) => cubit.toggleLike(tPost),
        expect: () => [
          // Optimistic update (server confirms same state, so no duplicate emission)
          isA<FeedState>()
              .having((s) => s.posts[0].isLiked, 'isLiked', true)
              .having((s) => s.posts[0].likesCount, 'likesCount', 11),
        ],
      );

      blocTest<FeedCubit, FeedState>(
        'reverts optimistic update on failure',
        build: () {
          when(() => mockTogglePostLikeUseCase(any()))
              .thenAnswer((_) async => const Left(ServerFailure('Like failed')));
          return buildCubit();
        },
        seed: () => FeedState(posts: tPosts),
        act: (cubit) => cubit.toggleLike(tPost),
        expect: () => [
          // Optimistic update
          isA<FeedState>()
              .having((s) => s.posts[0].isLiked, 'isLiked', true),
          // Revert
          isA<FeedState>()
              .having((s) => s.posts[0].isLiked, 'isLiked', false),
          // Error set
          isA<FeedState>()
              .having((s) => s.error, 'error', 'Like failed'),
        ],
      );

      blocTest<FeedCubit, FeedState>(
        'handles unlike (already liked post)',
        build: () {
          final unlikedPost = tPosts[1].copyWith(isLiked: false, likesCount: 19);
          when(() => mockTogglePostLikeUseCase(any()))
              .thenAnswer((_) async => Right(unlikedPost));
          return buildCubit();
        },
        seed: () => FeedState(posts: tPosts),
        act: (cubit) => cubit.toggleLike(tPosts[1]), // Already liked
        expect: () => [
          // Optimistic update (server confirms same state, so no duplicate emission)
          isA<FeedState>()
              .having((s) => s.posts[1].isLiked, 'isLiked', false)
              .having((s) => s.posts[1].likesCount, 'likesCount', 19),
        ],
      );
    });

    group('toggleSave', () {
      final tPost = tPosts[0];
      final tSavedPost = tPost.copyWith(isSaved: true);

      blocTest<FeedCubit, FeedState>(
        'performs optimistic update then confirms with server result',
        build: () {
          when(() => mockTogglePostSaveUseCase(any()))
              .thenAnswer((_) async => Right(tSavedPost));
          return buildCubit();
        },
        seed: () => FeedState(posts: tPosts),
        act: (cubit) => cubit.toggleSave(tPost),
        expect: () => [
          // Optimistic update (server confirms same state, so no duplicate emission)
          isA<FeedState>()
              .having((s) => s.posts[0].isSaved, 'isSaved', true),
        ],
      );

      blocTest<FeedCubit, FeedState>(
        'reverts optimistic update on failure',
        build: () {
          when(() => mockTogglePostSaveUseCase(any()))
              .thenAnswer((_) async => const Left(ServerFailure('Save failed')));
          return buildCubit();
        },
        seed: () => FeedState(posts: tPosts),
        act: (cubit) => cubit.toggleSave(tPost),
        expect: () => [
          // Optimistic update
          isA<FeedState>()
              .having((s) => s.posts[0].isSaved, 'isSaved', true),
          // Revert
          isA<FeedState>()
              .having((s) => s.posts[0].isSaved, 'isSaved', false),
          // Error set
          isA<FeedState>()
              .having((s) => s.error, 'error', 'Save failed'),
        ],
      );
    });

    group('clearError', () {
      blocTest<FeedCubit, FeedState>(
        'clears error message',
        build: () => buildCubit(),
        seed: () => const FeedState(error: 'Some error'),
        act: (cubit) => cubit.clearError(),
        expect: () => [
          const FeedState(error: null),
        ],
      );
    });
  });

  group('FeedState', () {
    test('initial state has correct properties', () {
      const state = FeedState();
      expect(state.posts, isEmpty);
      expect(state.trendingTags, isEmpty);
      expect(state.status, FeedStatus.initial);
      expect(state.error, isNull);
      expect(state.currentPage, 1);
      expect(state.hasReachedEnd, false);
    });

    test('isLoading returns true when loading', () {
      const state = FeedState(status: FeedStatus.loading);
      expect(state.isLoading, true);
    });

    test('isLoadingMore returns true when loadingMore', () {
      const state = FeedState(status: FeedStatus.loadingMore);
      expect(state.isLoadingMore, true);
    });

    test('supports value equality', () {
      final state1 = FeedState(posts: tPosts);
      final state2 = FeedState(posts: tPosts);
      expect(state1, state2);
    });

    test('copyWith works correctly', () {
      const state = FeedState(error: 'Error');
      final newState = state.copyWith(clearError: true);
      expect(newState.error, isNull);
    });
  });
}
