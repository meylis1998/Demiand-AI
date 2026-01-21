import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/demigram/domain/entities/post.dart';
import 'package:demiand_ai/features/demigram/domain/repositories/demigram_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Use case for creating a post
class CreatePostUseCase {
  /// Creates a CreatePostUseCase
  const CreatePostUseCase(this._repository);

  final DemigramRepository _repository;

  /// Creates a new post
  Future<Either<Failure, Post>> call({
    required String content,
    List<String>? imagePaths,
    String? recipeId,
    List<String>? tags,
  }) {
    return _repository.createPost(
      content: content,
      imagePaths: imagePaths,
      recipeId: recipeId,
      tags: tags,
    );
  }
}

/// Use case for deleting a post
class DeletePostUseCase {
  /// Creates a DeletePostUseCase
  const DeletePostUseCase(this._repository);

  final DemigramRepository _repository;

  /// Deletes a post
  Future<Either<Failure, void>> call(String postId) {
    return _repository.deletePost(postId);
  }
}

/// Use case for toggling post like
class TogglePostLikeUseCase {
  /// Creates a TogglePostLikeUseCase
  const TogglePostLikeUseCase(this._repository);

  final DemigramRepository _repository;

  /// Toggles like on a post
  Future<Either<Failure, Post>> call(Post post) {
    if (post.isLiked) {
      return _repository.unlikePost(post.id);
    }
    return _repository.likePost(post.id);
  }
}

/// Use case for toggling post save
class TogglePostSaveUseCase {
  /// Creates a TogglePostSaveUseCase
  const TogglePostSaveUseCase(this._repository);

  final DemigramRepository _repository;

  /// Toggles save on a post
  Future<Either<Failure, Post>> call(Post post) async {
    if (post.isSaved) {
      final result = await _repository.unsavePost(post.id);
      return result.map((_) => post.copyWith(isSaved: false));
    }
    final result = await _repository.savePost(post.id);
    return result.map((_) => post.copyWith(isSaved: true));
  }
}
