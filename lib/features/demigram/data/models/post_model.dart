import 'package:demiand_ai/features/demigram/domain/entities/post.dart';

/// Data model for Post
class PostModel extends Post {
  /// Creates a PostModel
  const PostModel({
    required super.id,
    required super.authorId,
    required super.authorName,
    required super.content,
    required super.createdAt,
    super.authorAvatarUrl,
    super.images = const [],
    super.recipeId,
    super.recipeName,
    super.recipeImageUrl,
    super.likesCount = 0,
    super.commentsCount = 0,
    super.sharesCount = 0,
    super.isLiked = false,
    super.isSaved = false,
    super.tags = const [],
    super.metadata = const {},
  });

  /// Creates a PostModel from JSON
  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      id: json['id'] as String,
      authorId: json['author_id'] as String,
      authorName: json['author_name'] as String,
      authorAvatarUrl: json['author_avatar_url'] as String?,
      content: json['content'] as String,
      images: (json['images'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      createdAt: DateTime.parse(json['created_at'] as String),
      recipeId: json['recipe_id'] as String?,
      recipeName: json['recipe_name'] as String?,
      recipeImageUrl: json['recipe_image_url'] as String?,
      likesCount: (json['likes_count'] as num?)?.toInt() ?? 0,
      commentsCount: (json['comments_count'] as num?)?.toInt() ?? 0,
      sharesCount: (json['shares_count'] as num?)?.toInt() ?? 0,
      isLiked: (json['is_liked'] as bool?) ?? false,
      isSaved: (json['is_saved'] as bool?) ?? false,
      tags: (json['tags'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      metadata: (json['metadata'] as Map<String, dynamic>?) ?? const {},
    );
  }

  /// Creates a PostModel from domain entity
  factory PostModel.fromEntity(Post post) {
    return PostModel(
      id: post.id,
      authorId: post.authorId,
      authorName: post.authorName,
      authorAvatarUrl: post.authorAvatarUrl,
      content: post.content,
      images: post.images,
      createdAt: post.createdAt,
      recipeId: post.recipeId,
      recipeName: post.recipeName,
      recipeImageUrl: post.recipeImageUrl,
      likesCount: post.likesCount,
      commentsCount: post.commentsCount,
      sharesCount: post.sharesCount,
      isLiked: post.isLiked,
      isSaved: post.isSaved,
      tags: post.tags,
      metadata: post.metadata,
    );
  }

  /// Converts to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'author_id': authorId,
      'author_name': authorName,
      'author_avatar_url': authorAvatarUrl,
      'content': content,
      'images': images,
      'created_at': createdAt.toIso8601String(),
      'recipe_id': recipeId,
      'recipe_name': recipeName,
      'recipe_image_url': recipeImageUrl,
      'likes_count': likesCount,
      'comments_count': commentsCount,
      'shares_count': sharesCount,
      'is_liked': isLiked,
      'is_saved': isSaved,
      'tags': tags,
      'metadata': metadata,
    };
  }
}

/// Data model for Comment
class CommentModel extends Comment {
  /// Creates a CommentModel
  const CommentModel({
    required super.id,
    required super.postId,
    required super.authorId,
    required super.authorName,
    required super.content,
    required super.createdAt,
    super.authorAvatarUrl,
    super.likesCount = 0,
    super.isLiked = false,
    super.parentCommentId,
    super.replies = const [],
  });

  /// Creates a CommentModel from JSON
  factory CommentModel.fromJson(Map<String, dynamic> json) {
    return CommentModel(
      id: json['id'] as String,
      postId: json['post_id'] as String,
      authorId: json['author_id'] as String,
      authorName: json['author_name'] as String,
      authorAvatarUrl: json['author_avatar_url'] as String?,
      content: json['content'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      likesCount: (json['likes_count'] as num?)?.toInt() ?? 0,
      isLiked: (json['is_liked'] as bool?) ?? false,
      parentCommentId: json['parent_comment_id'] as String?,
      replies: (json['replies'] as List<dynamic>?)
              ?.map((e) => CommentModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }

  /// Creates a CommentModel from domain entity
  factory CommentModel.fromEntity(Comment comment) {
    return CommentModel(
      id: comment.id,
      postId: comment.postId,
      authorId: comment.authorId,
      authorName: comment.authorName,
      authorAvatarUrl: comment.authorAvatarUrl,
      content: comment.content,
      createdAt: comment.createdAt,
      likesCount: comment.likesCount,
      isLiked: comment.isLiked,
      parentCommentId: comment.parentCommentId,
      replies: comment.replies,
    );
  }

  /// Converts to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'post_id': postId,
      'author_id': authorId,
      'author_name': authorName,
      'author_avatar_url': authorAvatarUrl,
      'content': content,
      'created_at': createdAt.toIso8601String(),
      'likes_count': likesCount,
      'is_liked': isLiked,
      'parent_comment_id': parentCommentId,
      'replies':
          replies.map((e) => CommentModel.fromEntity(e).toJson()).toList(),
    };
  }
}
