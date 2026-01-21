import 'package:demiand_ai/core/api/api_client.dart';
import 'package:demiand_ai/features/demigram/data/models/post_model.dart';
import 'package:demiand_ai/features/demigram/data/models/social_user_model.dart';
import 'package:uuid/uuid.dart';

/// Remote data source for Demigram API
abstract class DemigramRemoteDataSource {
  /// Gets feed posts
  Future<List<PostModel>> getFeed({int page, int limit});

  /// Gets user posts
  Future<List<PostModel>> getUserPosts({
    required String userId,
    int page,
    int limit,
  });

  /// Gets a post by ID
  Future<PostModel> getPostById(String postId);

  /// Creates a post
  Future<PostModel> createPost({
    required String content,
    List<String>? imagePaths,
    String? recipeId,
    List<String>? tags,
  });

  /// Deletes a post
  Future<void> deletePost(String postId);

  /// Likes a post
  Future<PostModel> likePost(String postId);

  /// Unlikes a post
  Future<PostModel> unlikePost(String postId);

  /// Saves a post
  Future<void> savePost(String postId);

  /// Unsaves a post
  Future<void> unsavePost(String postId);

  /// Gets saved posts
  Future<List<PostModel>> getSavedPosts({int page, int limit});

  /// Gets comments
  Future<List<CommentModel>> getComments({
    required String postId,
    int page,
    int limit,
  });

  /// Adds a comment
  Future<CommentModel> addComment({
    required String postId,
    required String content,
    String? parentCommentId,
  });

  /// Deletes a comment
  Future<void> deleteComment(String commentId);

  /// Likes a comment
  Future<CommentModel> likeComment(String commentId);

  /// Unlikes a comment
  Future<CommentModel> unlikeComment(String commentId);

  /// Gets user profile
  Future<SocialUserModel> getUserProfile(String userId);

  /// Follows a user
  Future<SocialUserModel> followUser(String userId);

  /// Unfollows a user
  Future<SocialUserModel> unfollowUser(String userId);

  /// Gets followers
  Future<List<SocialUserModel>> getFollowers({
    required String userId,
    int page,
    int limit,
  });

  /// Gets following
  Future<List<SocialUserModel>> getFollowing({
    required String userId,
    int page,
    int limit,
  });

  /// Searches posts
  Future<List<PostModel>> searchPosts({
    required String query,
    int page,
    int limit,
  });

  /// Searches users
  Future<List<SocialUserModel>> searchUsers({
    required String query,
    int page,
    int limit,
  });

  /// Gets trending tags
  Future<List<String>> getTrendingTags();

  /// Gets posts by tag
  Future<List<PostModel>> getPostsByTag({
    required String tag,
    int page,
    int limit,
  });
}

/// Implementation of DemigramRemoteDataSource
class DemigramRemoteDataSourceImpl implements DemigramRemoteDataSource {
  /// Creates a DemigramRemoteDataSourceImpl
  DemigramRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;
  final _uuid = const Uuid();

  @override
  Future<List<PostModel>> getFeed({int page = 1, int limit = 20}) async {
    // TODO: Implement actual API call
    await Future<void>.delayed(const Duration(milliseconds: 500));
    return _generateMockPosts(10);
  }

  @override
  Future<List<PostModel>> getUserPosts({
    required String userId,
    int page = 1,
    int limit = 20,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    return _generateMockPosts(5, authorId: userId);
  }

  @override
  Future<PostModel> getPostById(String postId) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return _generateMockPost(postId: postId);
  }

  @override
  Future<PostModel> createPost({
    required String content,
    List<String>? imagePaths,
    String? recipeId,
    List<String>? tags,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    return PostModel(
      id: _uuid.v4(),
      authorId: 'current_user',
      authorName: 'You',
      content: content,
      images: imagePaths ?? const [],
      createdAt: DateTime.now(),
      recipeId: recipeId,
      tags: tags ?? const [],
    );
  }

  @override
  Future<void> deletePost(String postId) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
  }

  @override
  Future<PostModel> likePost(String postId) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final post = await getPostById(postId);
    return PostModel.fromEntity(post.copyWith(
      isLiked: true,
      likesCount: post.likesCount + 1,
    ));
  }

  @override
  Future<PostModel> unlikePost(String postId) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final post = await getPostById(postId);
    return PostModel.fromEntity(post.copyWith(
      isLiked: false,
      likesCount: (post.likesCount - 1).clamp(0, 999999),
    ));
  }

  @override
  Future<void> savePost(String postId) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
  }

  @override
  Future<void> unsavePost(String postId) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
  }

  @override
  Future<List<PostModel>> getSavedPosts({int page = 1, int limit = 20}) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    return _generateMockPosts(3);
  }

  @override
  Future<List<CommentModel>> getComments({
    required String postId,
    int page = 1,
    int limit = 20,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return _generateMockComments(postId, 5);
  }

  @override
  Future<CommentModel> addComment({
    required String postId,
    required String content,
    String? parentCommentId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return CommentModel(
      id: _uuid.v4(),
      postId: postId,
      authorId: 'current_user',
      authorName: 'You',
      content: content,
      createdAt: DateTime.now(),
      parentCommentId: parentCommentId,
    );
  }

  @override
  Future<void> deleteComment(String commentId) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
  }

  @override
  Future<CommentModel> likeComment(String commentId) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return CommentModel(
      id: commentId,
      postId: 'post_1',
      authorId: 'user_1',
      authorName: 'User',
      content: 'Comment',
      createdAt: DateTime.now(),
      isLiked: true,
      likesCount: 1,
    );
  }

  @override
  Future<CommentModel> unlikeComment(String commentId) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return CommentModel(
      id: commentId,
      postId: 'post_1',
      authorId: 'user_1',
      authorName: 'User',
      content: 'Comment',
      createdAt: DateTime.now(),
      isLiked: false,
      likesCount: 0,
    );
  }

  @override
  Future<SocialUserModel> getUserProfile(String userId) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return _generateMockUser(userId);
  }

  @override
  Future<SocialUserModel> followUser(String userId) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final user = await getUserProfile(userId);
    return SocialUserModel.fromEntity(user.copyWith(
      isFollowing: true,
      followersCount: user.followersCount + 1,
    ));
  }

  @override
  Future<SocialUserModel> unfollowUser(String userId) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final user = await getUserProfile(userId);
    return SocialUserModel.fromEntity(user.copyWith(
      isFollowing: false,
      followersCount: (user.followersCount - 1).clamp(0, 999999),
    ));
  }

  @override
  Future<List<SocialUserModel>> getFollowers({
    required String userId,
    int page = 1,
    int limit = 20,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    return List.generate(5, (i) => _generateMockUser('follower_$i'));
  }

  @override
  Future<List<SocialUserModel>> getFollowing({
    required String userId,
    int page = 1,
    int limit = 20,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    return List.generate(5, (i) => _generateMockUser('following_$i'));
  }

  @override
  Future<List<PostModel>> searchPosts({
    required String query,
    int page = 1,
    int limit = 20,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return _generateMockPosts(5);
  }

  @override
  Future<List<SocialUserModel>> searchUsers({
    required String query,
    int page = 1,
    int limit = 20,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return List.generate(3, (i) => _generateMockUser('search_$i'));
  }

  @override
  Future<List<String>> getTrendingTags() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return [
      'homemade',
      'cooking',
      'healthyfood',
      'dinner',
      'recipe',
      'foodie',
      'yummy',
      'delicious',
    ];
  }

  @override
  Future<List<PostModel>> getPostsByTag({
    required String tag,
    int page = 1,
    int limit = 20,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    return _generateMockPosts(8).map((p) => PostModel.fromEntity(
      p.copyWith(tags: [tag, ...p.tags]),
    )).toList();
  }

  List<PostModel> _generateMockPosts(int count, {String? authorId}) {
    return List.generate(count, (i) => _generateMockPost(
      postId: 'post_$i',
      authorId: authorId,
    ));
  }

  PostModel _generateMockPost({String? postId, String? authorId}) {
    final id = postId ?? _uuid.v4();
    return PostModel(
      id: id,
      authorId: authorId ?? 'user_${id.hashCode % 10}',
      authorName: 'Chef ${id.hashCode % 10}',
      content: 'Just made this amazing dish! The secret ingredient is love '
          '(and a bit of garlic). #homemade #cooking',
      images: [
        'https://picsum.photos/seed/$id/400/300',
      ],
      createdAt: DateTime.now().subtract(Duration(hours: id.hashCode % 48)),
      likesCount: id.hashCode % 100,
      commentsCount: id.hashCode % 20,
      sharesCount: id.hashCode % 10,
      isLiked: id.hashCode % 2 == 0,
      tags: ['homemade', 'cooking'],
    );
  }

  List<CommentModel> _generateMockComments(String postId, int count) {
    return List.generate(count, (i) => CommentModel(
      id: 'comment_${postId}_$i',
      postId: postId,
      authorId: 'user_$i',
      authorName: 'Commenter $i',
      content: 'This looks delicious! Great job!',
      createdAt: DateTime.now().subtract(Duration(minutes: i * 30)),
      likesCount: i * 2,
      isLiked: i % 2 == 0,
    ));
  }

  SocialUserModel _generateMockUser(String userId) {
    return SocialUserModel(
      id: userId,
      username: 'chef_$userId',
      displayName: 'Chef ${userId.split('_').last}',
      bio: 'Passionate home cook sharing recipes and tips!',
      postsCount: userId.hashCode % 50,
      followersCount: userId.hashCode % 1000,
      followingCount: userId.hashCode % 500,
      isFollowing: userId.hashCode % 2 == 0,
      recipesCount: userId.hashCode % 30,
    );
  }
}
