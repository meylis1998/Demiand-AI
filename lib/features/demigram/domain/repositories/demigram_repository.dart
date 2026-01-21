import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/demigram/domain/entities/post.dart';
import 'package:demiand_ai/features/demigram/domain/entities/social_user.dart';
import 'package:fpdart/fpdart.dart';

/// Repository interface for Demigram social features
abstract class DemigramRepository {
  /// Gets the feed posts
  Future<Either<Failure, List<Post>>> getFeed({
    int page = 1,
    int limit = 20,
  });

  /// Gets posts by a specific user
  Future<Either<Failure, List<Post>>> getUserPosts({
    required String userId,
    int page = 1,
    int limit = 20,
  });

  /// Gets a single post by ID
  Future<Either<Failure, Post>> getPostById(String postId);

  /// Creates a new post
  Future<Either<Failure, Post>> createPost({
    required String content,
    List<String>? imagePaths,
    String? recipeId,
    List<String>? tags,
  });

  /// Deletes a post
  Future<Either<Failure, void>> deletePost(String postId);

  /// Likes a post
  Future<Either<Failure, Post>> likePost(String postId);

  /// Unlikes a post
  Future<Either<Failure, Post>> unlikePost(String postId);

  /// Saves a post
  Future<Either<Failure, void>> savePost(String postId);

  /// Unsaves a post
  Future<Either<Failure, void>> unsavePost(String postId);

  /// Gets saved posts
  Future<Either<Failure, List<Post>>> getSavedPosts({
    int page = 1,
    int limit = 20,
  });

  /// Gets comments for a post
  Future<Either<Failure, List<Comment>>> getComments({
    required String postId,
    int page = 1,
    int limit = 20,
  });

  /// Adds a comment to a post
  Future<Either<Failure, Comment>> addComment({
    required String postId,
    required String content,
    String? parentCommentId,
  });

  /// Deletes a comment
  Future<Either<Failure, void>> deleteComment(String commentId);

  /// Likes a comment
  Future<Either<Failure, Comment>> likeComment(String commentId);

  /// Unlikes a comment
  Future<Either<Failure, Comment>> unlikeComment(String commentId);

  /// Gets a user profile
  Future<Either<Failure, SocialUser>> getUserProfile(String userId);

  /// Follows a user
  Future<Either<Failure, SocialUser>> followUser(String userId);

  /// Unfollows a user
  Future<Either<Failure, SocialUser>> unfollowUser(String userId);

  /// Gets followers of a user
  Future<Either<Failure, List<SocialUser>>> getFollowers({
    required String userId,
    int page = 1,
    int limit = 20,
  });

  /// Gets users that a user is following
  Future<Either<Failure, List<SocialUser>>> getFollowing({
    required String userId,
    int page = 1,
    int limit = 20,
  });

  /// Searches for posts
  Future<Either<Failure, List<Post>>> searchPosts({
    required String query,
    int page = 1,
    int limit = 20,
  });

  /// Searches for users
  Future<Either<Failure, List<SocialUser>>> searchUsers({
    required String query,
    int page = 1,
    int limit = 20,
  });

  /// Gets trending tags
  Future<Either<Failure, List<String>>> getTrendingTags();

  /// Gets posts by tag
  Future<Either<Failure, List<Post>>> getPostsByTag({
    required String tag,
    int page = 1,
    int limit = 20,
  });
}
