import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/demigram/domain/entities/post.dart';
import 'package:demiand_ai/features/demigram/domain/entities/social_user.dart';
import 'package:demiand_ai/features/demigram/domain/repositories/demigram_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Use case for getting a user profile
class GetUserProfileUseCase {
  /// Creates a GetUserProfileUseCase
  const GetUserProfileUseCase(this._repository);

  final DemigramRepository _repository;

  /// Gets a user profile
  Future<Either<Failure, SocialUser>> call(String userId) {
    return _repository.getUserProfile(userId);
  }
}

/// Use case for toggling follow
class ToggleFollowUseCase {
  /// Creates a ToggleFollowUseCase
  const ToggleFollowUseCase(this._repository);

  final DemigramRepository _repository;

  /// Toggles follow on a user
  Future<Either<Failure, SocialUser>> call(SocialUser user) {
    if (user.isFollowing) {
      return _repository.unfollowUser(user.id);
    }
    return _repository.followUser(user.id);
  }
}

/// Use case for getting followers
class GetFollowersUseCase {
  /// Creates a GetFollowersUseCase
  const GetFollowersUseCase(this._repository);

  final DemigramRepository _repository;

  /// Gets paginated followers for a user
  Future<Either<Failure, List<SocialUser>>> call({
    required String userId,
    int page = 1,
    int limit = 20,
  }) {
    return _repository.getFollowers(userId: userId, page: page, limit: limit);
  }
}

/// Use case for getting following
class GetFollowingUseCase {
  /// Creates a GetFollowingUseCase
  const GetFollowingUseCase(this._repository);

  final DemigramRepository _repository;

  /// Gets paginated following for a user
  Future<Either<Failure, List<SocialUser>>> call({
    required String userId,
    int page = 1,
    int limit = 20,
  }) {
    return _repository.getFollowing(userId: userId, page: page, limit: limit);
  }
}

/// Use case for searching posts
class SearchPostsUseCase {
  /// Creates a SearchPostsUseCase
  const SearchPostsUseCase(this._repository);

  final DemigramRepository _repository;

  /// Searches posts by query
  Future<Either<Failure, List<Post>>> call({
    required String query,
    int page = 1,
    int limit = 20,
  }) {
    return _repository.searchPosts(query: query, page: page, limit: limit);
  }
}

/// Use case for searching users
class SearchUsersUseCase {
  /// Creates a SearchUsersUseCase
  const SearchUsersUseCase(this._repository);

  final DemigramRepository _repository;

  /// Searches users by query
  Future<Either<Failure, List<SocialUser>>> call({
    required String query,
    int page = 1,
    int limit = 20,
  }) {
    return _repository.searchUsers(query: query, page: page, limit: limit);
  }
}

/// Use case for getting trending tags
class GetTrendingTagsUseCase {
  /// Creates a GetTrendingTagsUseCase
  const GetTrendingTagsUseCase(this._repository);

  final DemigramRepository _repository;

  /// Gets trending tags
  Future<Either<Failure, List<String>>> call() {
    return _repository.getTrendingTags();
  }
}

/// Use case for getting posts by tag
class GetPostsByTagUseCase {
  /// Creates a GetPostsByTagUseCase
  const GetPostsByTagUseCase(this._repository);

  final DemigramRepository _repository;

  /// Gets posts by tag
  Future<Either<Failure, List<Post>>> call({
    required String tag,
    int page = 1,
    int limit = 20,
  }) {
    return _repository.getPostsByTag(tag: tag, page: page, limit: limit);
  }
}
