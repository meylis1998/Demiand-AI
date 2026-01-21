import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/demigram/domain/entities/post.dart';
import 'package:demiand_ai/features/demigram/domain/repositories/demigram_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Use case for getting comments
class GetCommentsUseCase {
  /// Creates a GetCommentsUseCase
  const GetCommentsUseCase(this._repository);

  final DemigramRepository _repository;

  /// Gets paginated comments for a post
  Future<Either<Failure, List<Comment>>> call({
    required String postId,
    int page = 1,
    int limit = 20,
  }) {
    return _repository.getComments(postId: postId, page: page, limit: limit);
  }
}

/// Use case for adding a comment
class AddCommentUseCase {
  /// Creates an AddCommentUseCase
  const AddCommentUseCase(this._repository);

  final DemigramRepository _repository;

  /// Adds a comment to a post
  Future<Either<Failure, Comment>> call({
    required String postId,
    required String content,
    String? parentCommentId,
  }) {
    return _repository.addComment(
      postId: postId,
      content: content,
      parentCommentId: parentCommentId,
    );
  }
}

/// Use case for deleting a comment
class DeleteCommentUseCase {
  /// Creates a DeleteCommentUseCase
  const DeleteCommentUseCase(this._repository);

  final DemigramRepository _repository;

  /// Deletes a comment
  Future<Either<Failure, void>> call(String commentId) {
    return _repository.deleteComment(commentId);
  }
}

/// Use case for toggling comment like
class ToggleCommentLikeUseCase {
  /// Creates a ToggleCommentLikeUseCase
  const ToggleCommentLikeUseCase(this._repository);

  final DemigramRepository _repository;

  /// Toggles like on a comment
  Future<Either<Failure, Comment>> call(Comment comment) {
    if (comment.isLiked) {
      return _repository.unlikeComment(comment.id);
    }
    return _repository.likeComment(comment.id);
  }
}
