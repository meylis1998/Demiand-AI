import 'package:equatable/equatable.dart';

/// Represents a social post in Demigram
class Post extends Equatable {
  /// Creates a Post
  const Post({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.content,
    required this.createdAt,
    this.authorAvatarUrl,
    this.images = const [],
    this.recipeId,
    this.recipeName,
    this.recipeImageUrl,
    this.likesCount = 0,
    this.commentsCount = 0,
    this.sharesCount = 0,
    this.isLiked = false,
    this.isSaved = false,
    this.tags = const [],
    this.metadata = const {},
  });

  /// Unique post identifier
  final String id;

  /// Author's user ID
  final String authorId;

  /// Author's display name
  final String authorName;

  /// Author's avatar URL
  final String? authorAvatarUrl;

  /// Post content/text
  final String content;

  /// Images attached to the post
  final List<String> images;

  /// When the post was created
  final DateTime createdAt;

  /// Associated recipe ID (if any)
  final String? recipeId;

  /// Associated recipe name
  final String? recipeName;

  /// Associated recipe image
  final String? recipeImageUrl;

  /// Number of likes
  final int likesCount;

  /// Number of comments
  final int commentsCount;

  /// Number of shares
  final int sharesCount;

  /// Whether current user has liked this post
  final bool isLiked;

  /// Whether current user has saved this post
  final bool isSaved;

  /// Tags/hashtags
  final List<String> tags;

  /// Additional metadata
  final Map<String, dynamic> metadata;

  /// Whether the post has a recipe attached
  bool get hasRecipe => recipeId != null;

  /// Whether the post has images
  bool get hasImages => images.isNotEmpty;

  /// Creates a copy with updated fields
  Post copyWith({
    String? id,
    String? authorId,
    String? authorName,
    String? authorAvatarUrl,
    String? content,
    List<String>? images,
    DateTime? createdAt,
    String? recipeId,
    String? recipeName,
    String? recipeImageUrl,
    int? likesCount,
    int? commentsCount,
    int? sharesCount,
    bool? isLiked,
    bool? isSaved,
    List<String>? tags,
    Map<String, dynamic>? metadata,
  }) {
    return Post(
      id: id ?? this.id,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      authorAvatarUrl: authorAvatarUrl ?? this.authorAvatarUrl,
      content: content ?? this.content,
      images: images ?? this.images,
      createdAt: createdAt ?? this.createdAt,
      recipeId: recipeId ?? this.recipeId,
      recipeName: recipeName ?? this.recipeName,
      recipeImageUrl: recipeImageUrl ?? this.recipeImageUrl,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      sharesCount: sharesCount ?? this.sharesCount,
      isLiked: isLiked ?? this.isLiked,
      isSaved: isSaved ?? this.isSaved,
      tags: tags ?? this.tags,
      metadata: metadata ?? this.metadata,
    );
  }

  @override
  List<Object?> get props => [
        id,
        authorId,
        authorName,
        authorAvatarUrl,
        content,
        images,
        createdAt,
        recipeId,
        recipeName,
        recipeImageUrl,
        likesCount,
        commentsCount,
        sharesCount,
        isLiked,
        isSaved,
        tags,
        metadata,
      ];
}

/// Represents a comment on a post
class Comment extends Equatable {
  /// Creates a Comment
  const Comment({
    required this.id,
    required this.postId,
    required this.authorId,
    required this.authorName,
    required this.content,
    required this.createdAt,
    this.authorAvatarUrl,
    this.likesCount = 0,
    this.isLiked = false,
    this.parentCommentId,
    this.replies = const [],
  });

  /// Unique comment identifier
  final String id;

  /// Parent post ID
  final String postId;

  /// Author's user ID
  final String authorId;

  /// Author's display name
  final String authorName;

  /// Author's avatar URL
  final String? authorAvatarUrl;

  /// Comment content
  final String content;

  /// When the comment was created
  final DateTime createdAt;

  /// Number of likes
  final int likesCount;

  /// Whether current user has liked this comment
  final bool isLiked;

  /// Parent comment ID for replies
  final String? parentCommentId;

  /// Replies to this comment
  final List<Comment> replies;

  /// Whether this is a reply
  bool get isReply => parentCommentId != null;

  /// Creates a copy with updated fields
  Comment copyWith({
    String? id,
    String? postId,
    String? authorId,
    String? authorName,
    String? authorAvatarUrl,
    String? content,
    DateTime? createdAt,
    int? likesCount,
    bool? isLiked,
    String? parentCommentId,
    List<Comment>? replies,
  }) {
    return Comment(
      id: id ?? this.id,
      postId: postId ?? this.postId,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      authorAvatarUrl: authorAvatarUrl ?? this.authorAvatarUrl,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      likesCount: likesCount ?? this.likesCount,
      isLiked: isLiked ?? this.isLiked,
      parentCommentId: parentCommentId ?? this.parentCommentId,
      replies: replies ?? this.replies,
    );
  }

  @override
  List<Object?> get props => [
        id,
        postId,
        authorId,
        authorName,
        authorAvatarUrl,
        content,
        createdAt,
        likesCount,
        isLiked,
        parentCommentId,
        replies,
      ];
}
