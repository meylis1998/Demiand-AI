import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/demigram/data/datasources/demigram_remote_datasource.dart';
import 'package:demiand_ai/features/demigram/domain/entities/post.dart';
import 'package:demiand_ai/features/demigram/domain/entities/social_user.dart';
import 'package:demiand_ai/features/demigram/domain/repositories/demigram_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Implementation of DemigramRepository
class DemigramRepositoryImpl implements DemigramRepository {
  /// Creates a DemigramRepositoryImpl
  DemigramRepositoryImpl({
    required DemigramRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  final DemigramRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, List<Post>>> getFeed({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final posts = await _remoteDataSource.getFeed(page: page, limit: limit);
      return Right(posts);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Post>>> getUserPosts({
    required String userId,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final posts = await _remoteDataSource.getUserPosts(
        userId: userId,
        page: page,
        limit: limit,
      );
      return Right(posts);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Post>> getPostById(String postId) async {
    try {
      final post = await _remoteDataSource.getPostById(postId);
      return Right(post);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Post>> createPost({
    required String content,
    List<String>? imagePaths,
    String? recipeId,
    List<String>? tags,
  }) async {
    try {
      final post = await _remoteDataSource.createPost(
        content: content,
        imagePaths: imagePaths,
        recipeId: recipeId,
        tags: tags,
      );
      return Right(post);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deletePost(String postId) async {
    try {
      await _remoteDataSource.deletePost(postId);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Post>> likePost(String postId) async {
    try {
      final post = await _remoteDataSource.likePost(postId);
      return Right(post);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Post>> unlikePost(String postId) async {
    try {
      final post = await _remoteDataSource.unlikePost(postId);
      return Right(post);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> savePost(String postId) async {
    try {
      await _remoteDataSource.savePost(postId);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> unsavePost(String postId) async {
    try {
      await _remoteDataSource.unsavePost(postId);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Post>>> getSavedPosts({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final posts = await _remoteDataSource.getSavedPosts(
        page: page,
        limit: limit,
      );
      return Right(posts);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Comment>>> getComments({
    required String postId,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final comments = await _remoteDataSource.getComments(
        postId: postId,
        page: page,
        limit: limit,
      );
      return Right(comments);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Comment>> addComment({
    required String postId,
    required String content,
    String? parentCommentId,
  }) async {
    try {
      final comment = await _remoteDataSource.addComment(
        postId: postId,
        content: content,
        parentCommentId: parentCommentId,
      );
      return Right(comment);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteComment(String commentId) async {
    try {
      await _remoteDataSource.deleteComment(commentId);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Comment>> likeComment(String commentId) async {
    try {
      final comment = await _remoteDataSource.likeComment(commentId);
      return Right(comment);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Comment>> unlikeComment(String commentId) async {
    try {
      final comment = await _remoteDataSource.unlikeComment(commentId);
      return Right(comment);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, SocialUser>> getUserProfile(String userId) async {
    try {
      final user = await _remoteDataSource.getUserProfile(userId);
      return Right(user);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, SocialUser>> followUser(String userId) async {
    try {
      final user = await _remoteDataSource.followUser(userId);
      return Right(user);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, SocialUser>> unfollowUser(String userId) async {
    try {
      final user = await _remoteDataSource.unfollowUser(userId);
      return Right(user);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<SocialUser>>> getFollowers({
    required String userId,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final users = await _remoteDataSource.getFollowers(
        userId: userId,
        page: page,
        limit: limit,
      );
      return Right(users);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<SocialUser>>> getFollowing({
    required String userId,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final users = await _remoteDataSource.getFollowing(
        userId: userId,
        page: page,
        limit: limit,
      );
      return Right(users);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Post>>> searchPosts({
    required String query,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final posts = await _remoteDataSource.searchPosts(
        query: query,
        page: page,
        limit: limit,
      );
      return Right(posts);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<SocialUser>>> searchUsers({
    required String query,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final users = await _remoteDataSource.searchUsers(
        query: query,
        page: page,
        limit: limit,
      );
      return Right(users);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<String>>> getTrendingTags() async {
    try {
      final tags = await _remoteDataSource.getTrendingTags();
      return Right(tags);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Post>>> getPostsByTag({
    required String tag,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final posts = await _remoteDataSource.getPostsByTag(
        tag: tag,
        page: page,
        limit: limit,
      );
      return Right(posts);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
