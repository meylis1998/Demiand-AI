import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/demigram/domain/entities/post.dart';
import 'package:demiand_ai/features/demigram/domain/repositories/demigram_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Use case for getting the feed
class GetFeedUseCase {
  /// Creates a GetFeedUseCase
  const GetFeedUseCase(this._repository);

  final DemigramRepository _repository;

  /// Gets paginated feed posts
  Future<Either<Failure, List<Post>>> call({
    int page = 1,
    int limit = 20,
  }) {
    return _repository.getFeed(page: page, limit: limit);
  }
}

/// Use case for getting user posts
class GetUserPostsUseCase {
  /// Creates a GetUserPostsUseCase
  const GetUserPostsUseCase(this._repository);

  final DemigramRepository _repository;

  /// Gets paginated posts for a user
  Future<Either<Failure, List<Post>>> call({
    required String userId,
    int page = 1,
    int limit = 20,
  }) {
    return _repository.getUserPosts(userId: userId, page: page, limit: limit);
  }
}

/// Use case for getting saved posts
class GetSavedPostsUseCase {
  /// Creates a GetSavedPostsUseCase
  const GetSavedPostsUseCase(this._repository);

  final DemigramRepository _repository;

  /// Gets paginated saved posts
  Future<Either<Failure, List<Post>>> call({
    int page = 1,
    int limit = 20,
  }) {
    return _repository.getSavedPosts(page: page, limit: limit);
  }
}

/// Use case for getting a single post
class GetPostByIdUseCase {
  /// Creates a GetPostByIdUseCase
  const GetPostByIdUseCase(this._repository);

  final DemigramRepository _repository;

  /// Gets a post by ID
  Future<Either<Failure, Post>> call(String postId) {
    return _repository.getPostById(postId);
  }
}
