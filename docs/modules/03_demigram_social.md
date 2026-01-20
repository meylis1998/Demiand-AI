# Module 3: Demigram Social Network

## Overview

Demigram is the first culinary social network specifically designed for air fryer enthusiasts. It enables users to share their cooking creations, discover dishes from the community, interact through likes and comments, and follow favorite creators. The platform integrates tightly with the recipe system, allowing users to link their posts to specific recipes.

> "Первая соцсеть для аэрогрилей — делитесь кулинарными шедеврами"

---

## 1. Feature Requirements

### 1.1 Functional Requirements

| ID | Feature | Description | Priority |
|----|---------|-------------|----------|
| DG-001 | Feed browsing | View posts from community | Must Have |
| DG-002 | Post creation | Share photos with captions | Must Have (by invitation) |
| DG-003 | Likes | Like posts from other users | Must Have |
| DG-004 | Comments | Comment on posts | Must Have |
| DG-005 | User profiles | View user's posts and info | Must Have |
| DG-006 | Following | Subscribe to users | Must Have |
| DG-007 | Recipe linking | Link post to a recipe | Should Have |
| DG-008 | Hashtags | Tag posts with hashtags | Should Have |
| DG-009 | Search | Find posts and users | Should Have |
| DG-010 | Notifications | Likes, comments, follows | Should Have |
| DG-011 | Report content | Flag inappropriate posts | Should Have |
| DG-012 | Save posts | Bookmark posts for later | Nice to Have |
| DG-013 | Stories | Ephemeral content | Nice to Have |
| DG-014 | Direct messages | Private messaging | Future |

### 1.2 Access Control

| Feature | All Users | Invited Users |
|---------|-----------|---------------|
| Browse feed | ✅ | ✅ |
| View posts | ✅ | ✅ |
| Like posts | ✅ | ✅ |
| Comment | ✅ | ✅ |
| View profiles | ✅ | ✅ |
| Follow users | ✅ | ✅ |
| Create posts | ❌ | ✅ |
| Request invite | ✅ | N/A |

### 1.3 Non-Functional Requirements

| ID | Requirement | Metric |
|----|-------------|--------|
| DG-NFR-001 | Feed load time | < 2 seconds |
| DG-NFR-002 | Image upload | < 10 seconds for 5MB |
| DG-NFR-003 | Infinite scroll | Smooth 60fps |
| DG-NFR-004 | Real-time likes | < 500ms update |
| DG-NFR-005 | Content moderation | < 1 hour review |

---

## 2. Data Models

### 2.1 Post Entity

```dart
/// Social post representing shared cooking content
class Post {
  final String id;
  final PostAuthor author;
  final DateTime createdAt;
  final DateTime? updatedAt;

  // Content
  final List<PostMedia> media;      // 1-10 images
  final String? caption;
  final List<String> hashtags;

  // Recipe integration
  final RecipeSummary? linkedRecipe;
  final CookingResult? cookingResult;

  // Engagement
  final int likesCount;
  final int commentsCount;
  final int savesCount;
  final int sharesCount;

  // User-specific state
  final bool isLikedByMe;
  final bool isSavedByMe;
  final bool isFollowingAuthor;

  // Metadata
  final PostVisibility visibility;
  final PostStatus status;
  final Location? location;

  const Post({
    required this.id,
    required this.author,
    required this.createdAt,
    this.updatedAt,
    required this.media,
    this.caption,
    this.hashtags = const [],
    this.linkedRecipe,
    this.cookingResult,
    this.likesCount = 0,
    this.commentsCount = 0,
    this.savesCount = 0,
    this.sharesCount = 0,
    this.isLikedByMe = false,
    this.isSavedByMe = false,
    this.isFollowingAuthor = false,
    this.visibility = PostVisibility.public,
    this.status = PostStatus.active,
    this.location,
  });
}

/// Post visibility options
enum PostVisibility {
  public,       // Visible to all users
  followers,    // Only followers can see
  private,      // Only the author
}

/// Post moderation status
enum PostStatus {
  pending,      // Awaiting moderation
  active,       // Published and visible
  hidden,       // Hidden by moderation
  deleted,      // Soft deleted
}

/// Post author information (subset of full profile)
class PostAuthor {
  final String id;
  final String username;
  final String? displayName;
  final String? avatarUrl;
  final bool isVerified;
  final bool isOfficial;      // DEMIAND team member

  const PostAuthor({
    required this.id,
    required this.username,
    this.displayName,
    this.avatarUrl,
    this.isVerified = false,
    this.isOfficial = false,
  });
}

/// Media item in a post
class PostMedia {
  final String id;
  final MediaType type;
  final String url;
  final String? thumbnailUrl;
  final int width;
  final int height;
  final double aspectRatio;
  final String? altText;
  final BlurHash? blurHash;     // Placeholder while loading

  const PostMedia({
    required this.id,
    required this.type,
    required this.url,
    this.thumbnailUrl,
    required this.width,
    required this.height,
    required this.aspectRatio,
    this.altText,
    this.blurHash,
  });
}

enum MediaType {
  image,
  video,
}

/// Blur hash for image placeholders
class BlurHash {
  final String hash;
  final int componentX;
  final int componentY;

  const BlurHash({
    required this.hash,
    this.componentX = 4,
    this.componentY = 3,
  });
}

/// Cooking result details for linked posts
class CookingResult {
  final int? temperature;         // Actual temp used
  final int? cookingTime;         // Actual time
  final CookingProgram? program;  // Program used
  final String? deviceModel;      // Air fryer model
  final CookingRating? rating;    // How it turned out
  final String? notes;            // Personal notes

  const CookingResult({
    this.temperature,
    this.cookingTime,
    this.program,
    this.deviceModel,
    this.rating,
    this.notes,
  });
}

enum CookingRating {
  perfect,      // Идеально
  good,         // Хорошо
  okay,         // Нормально
  needsWork,    // Нужно доработать
}

/// Geographic location (optional)
class Location {
  final String? name;
  final double? latitude;
  final double? longitude;

  const Location({this.name, this.latitude, this.longitude});
}
```

### 2.2 Comment Model

```dart
/// Comment on a post
class Comment {
  final String id;
  final String postId;
  final CommentAuthor author;
  final String text;
  final DateTime createdAt;
  final DateTime? updatedAt;

  // Engagement
  final int likesCount;
  final bool isLikedByMe;

  // Threading
  final String? parentCommentId;  // For replies
  final int repliesCount;
  final List<Comment>? replies;   // Loaded on demand

  // Mentions
  final List<UserMention> mentions;

  // Status
  final CommentStatus status;

  const Comment({
    required this.id,
    required this.postId,
    required this.author,
    required this.text,
    required this.createdAt,
    this.updatedAt,
    this.likesCount = 0,
    this.isLikedByMe = false,
    this.parentCommentId,
    this.repliesCount = 0,
    this.replies,
    this.mentions = const [],
    this.status = CommentStatus.active,
  });
}

class CommentAuthor {
  final String id;
  final String username;
  final String? avatarUrl;
  final bool isVerified;
  final bool isPostAuthor;  // Is this the post's author

  const CommentAuthor({
    required this.id,
    required this.username,
    this.avatarUrl,
    this.isVerified = false,
    this.isPostAuthor = false,
  });
}

class UserMention {
  final String userId;
  final String username;
  final int startIndex;
  final int endIndex;

  const UserMention({
    required this.userId,
    required this.username,
    required this.startIndex,
    required this.endIndex,
  });
}

enum CommentStatus {
  active,
  hidden,
  deleted,
}
```

### 2.3 User Profile Model

```dart
/// Full user profile for Demigram
class DemigramProfile {
  final String id;
  final String username;
  final String? displayName;
  final String? bio;
  final String? avatarUrl;
  final String? headerImageUrl;

  // Verification
  final bool isVerified;
  final bool isOfficial;
  final VerificationBadge? badge;

  // Stats
  final int postsCount;
  final int followersCount;
  final int followingCount;
  final int likesReceivedCount;

  // Relationship with current user
  final bool isFollowedByMe;
  final bool isFollowingMe;
  final bool isBlocked;
  final bool canPost;           // Has posting privileges

  // Featured content
  final List<Post>? pinnedPosts;
  final List<Recipe>? favoriteRecipes;

  // Device info (optional display)
  final String? primaryDevice;   // e.g., "DEMIAND TISON"

  // Timestamps
  final DateTime joinedAt;
  final DateTime? lastActiveAt;

  const DemigramProfile({
    required this.id,
    required this.username,
    this.displayName,
    this.bio,
    this.avatarUrl,
    this.headerImageUrl,
    this.isVerified = false,
    this.isOfficial = false,
    this.badge,
    this.postsCount = 0,
    this.followersCount = 0,
    this.followingCount = 0,
    this.likesReceivedCount = 0,
    this.isFollowedByMe = false,
    this.isFollowingMe = false,
    this.isBlocked = false,
    this.canPost = false,
    this.pinnedPosts,
    this.favoriteRecipes,
    this.primaryDevice,
    required this.joinedAt,
    this.lastActiveAt,
  });
}

/// Verification badge types
enum VerificationBadge {
  chef('Шеф-повар', '👨‍🍳'),
  topContributor('Топ автор', '⭐'),
  demiandTeam('Команда DEMIAND', '🔥'),
  earlyAdopter('Первопроходец', '🚀');

  final String displayName;
  final String emoji;
  const VerificationBadge(this.displayName, this.emoji);
}
```

### 2.4 Feed & Following Models

```dart
/// Feed types
enum FeedType {
  home,         // Posts from followed users + recommended
  discover,     // Trending and recommended posts
  following,    // Only from followed users
  saved,        // User's saved posts
}

/// Feed request parameters
class FeedRequest {
  final FeedType type;
  final String? cursor;
  final int limit;
  final List<String>? filterHashtags;
  final RecipeCategory? filterCategory;

  const FeedRequest({
    this.type = FeedType.home,
    this.cursor,
    this.limit = 20,
    this.filterHashtags,
    this.filterCategory,
  });
}

/// Cursor-based feed response
class FeedResponse {
  final List<Post> posts;
  final String? nextCursor;
  final bool hasMore;

  const FeedResponse({
    required this.posts,
    this.nextCursor,
    required this.hasMore,
  });
}

/// Follow relationship
class FollowRelation {
  final String userId;
  final String targetUserId;
  final DateTime followedAt;
  final bool notificationsEnabled;

  const FollowRelation({
    required this.userId,
    required this.targetUserId,
    required this.followedAt,
    this.notificationsEnabled = true,
  });
}

/// User list (followers/following)
class UserListResponse {
  final List<UserSummary> users;
  final String? nextCursor;
  final bool hasMore;

  const UserListResponse({
    required this.users,
    this.nextCursor,
    required this.hasMore,
  });
}

class UserSummary {
  final String id;
  final String username;
  final String? displayName;
  final String? avatarUrl;
  final bool isVerified;
  final bool isFollowedByMe;
  final int postsCount;

  const UserSummary({
    required this.id,
    required this.username,
    this.displayName,
    this.avatarUrl,
    this.isVerified = false,
    this.isFollowedByMe = false,
    this.postsCount = 0,
  });
}
```

### 2.5 Notification Model

```dart
/// Social notification
class SocialNotification {
  final String id;
  final NotificationType type;
  final DateTime createdAt;
  final bool isRead;

  // Actor (who triggered the notification)
  final UserSummary actor;

  // Target content
  final String? postId;
  final String? commentId;
  final Post? post;           // For preview
  final String? commentText;  // For comment preview

  const SocialNotification({
    required this.id,
    required this.type,
    required this.createdAt,
    this.isRead = false,
    required this.actor,
    this.postId,
    this.commentId,
    this.post,
    this.commentText,
  });
}

enum NotificationType {
  like('поставил(а) лайк вашей публикации'),
  comment('прокомментировал(а) вашу публикацию'),
  commentLike('понравился ваш комментарий'),
  follow('подписался(ась) на вас'),
  mention('упомянул(а) вас в комментарии'),
  postFromFollowing('опубликовал(а) новый пост'),
  inviteGranted('вы получили приглашение публиковать посты');

  final String message;
  const NotificationType(this.message);
}
```

---

## 3. API Contracts

### 3.1 Feed Endpoints

```yaml
# Feed API Endpoints

# Get feed
GET /api/v1/demigram/feed
  Query Parameters:
    - type: string (home|discover|following|saved)
    - cursor: string? (for pagination)
    - limit: int (default: 20, max: 50)
    - hashtag: string? (filter by hashtag)
    - category: string? (filter by recipe category)
  Response: FeedResponse

# Get single post
GET /api/v1/demigram/posts/{id}
  Response: Post

# Get trending hashtags
GET /api/v1/demigram/hashtags/trending
  Query Parameters:
    - limit: int (default: 10)
  Response: List<TrendingHashtag>

TrendingHashtag:
  tag: string
  posts_count: int
  trend_direction: up|down|stable

# Search posts
GET /api/v1/demigram/search
  Query Parameters:
    - q: string (search query)
    - type: string (posts|users|hashtags)
    - cursor: string?
    - limit: int
  Response: SearchResults

SearchResults:
  posts: Post[]?
  users: UserSummary[]?
  hashtags: TrendingHashtag[]?
  next_cursor: string?
```

### 3.2 Post Management Endpoints

```yaml
# Post Management API

# Create post (requires posting privileges)
POST /api/v1/demigram/posts
  Headers:
    - Content-Type: multipart/form-data
  Body:
    - images: File[] (1-10 images, max 10MB each)
    - caption: string? (max 2200 chars)
    - hashtags: string[]? (max 30)
    - linked_recipe_id: string?
    - cooking_result: CookingResult? (JSON)
    - location: Location? (JSON)
    - visibility: string (public|followers|private)
  Response: Post

# Update post
PATCH /api/v1/demigram/posts/{id}
  Body:
    caption: string?
    hashtags: string[]?
    visibility: string?
  Response: Post

# Delete post
DELETE /api/v1/demigram/posts/{id}
  Response: { success: bool }

# Report post
POST /api/v1/demigram/posts/{id}/report
  Body:
    reason: string (spam|inappropriate|harassment|other)
    details: string?
  Response: { report_id: string }
```

### 3.3 Engagement Endpoints

```yaml
# Engagement API

# Like/unlike post
POST /api/v1/demigram/posts/{id}/like
  Response:
    is_liked: bool
    likes_count: int

# Save/unsave post
POST /api/v1/demigram/posts/{id}/save
  Response:
    is_saved: bool

# Get post likes (users who liked)
GET /api/v1/demigram/posts/{id}/likes
  Query Parameters:
    - cursor: string?
    - limit: int
  Response: UserListResponse

# Get comments
GET /api/v1/demigram/posts/{id}/comments
  Query Parameters:
    - cursor: string?
    - limit: int (default: 20)
    - sort: string (newest|oldest|popular)
  Response:
    comments: Comment[]
    next_cursor: string?
    total_count: int

# Add comment
POST /api/v1/demigram/posts/{id}/comments
  Body:
    text: string (max 1000 chars)
    parent_comment_id: string? (for replies)
  Response: Comment

# Like/unlike comment
POST /api/v1/demigram/comments/{id}/like
  Response:
    is_liked: bool
    likes_count: int

# Delete comment
DELETE /api/v1/demigram/comments/{id}
  Response: { success: bool }

# Get comment replies
GET /api/v1/demigram/comments/{id}/replies
  Query Parameters:
    - cursor: string?
    - limit: int
  Response:
    replies: Comment[]
    next_cursor: string?
```

### 3.4 User & Follow Endpoints

```yaml
# User API

# Get user profile
GET /api/v1/demigram/users/{username}
  Response: DemigramProfile

# Get user's posts
GET /api/v1/demigram/users/{username}/posts
  Query Parameters:
    - cursor: string?
    - limit: int
  Response: FeedResponse

# Follow/unfollow user
POST /api/v1/demigram/users/{username}/follow
  Response:
    is_following: bool
    followers_count: int

# Get followers
GET /api/v1/demigram/users/{username}/followers
  Query Parameters:
    - cursor: string?
    - limit: int
  Response: UserListResponse

# Get following
GET /api/v1/demigram/users/{username}/following
  Query Parameters:
    - cursor: string?
    - limit: int
  Response: UserListResponse

# Block/unblock user
POST /api/v1/demigram/users/{username}/block
  Response: { is_blocked: bool }

# Request posting privileges
POST /api/v1/demigram/request-invite
  Body:
    reason: string?
  Response:
    request_id: string
    status: pending|approved|rejected
```

### 3.5 Notification Endpoints

```yaml
# Notifications API

# Get notifications
GET /api/v1/demigram/notifications
  Query Parameters:
    - cursor: string?
    - limit: int
    - unread_only: bool
  Response:
    notifications: SocialNotification[]
    next_cursor: string?
    unread_count: int

# Mark notifications as read
POST /api/v1/demigram/notifications/read
  Body:
    notification_ids: string[]? (null = mark all)
  Response: { unread_count: int }

# Get unread count
GET /api/v1/demigram/notifications/count
  Response: { unread_count: int }
```

---

## 4. State Management (BLoC)

### 4.1 Events and States

```dart
/// Feed events
@freezed
class FeedEvent with _$FeedEvent {
  const factory FeedEvent.loadInitial() = FeedLoadInitial;
  const factory FeedEvent.refresh() = FeedRefresh;
  const factory FeedEvent.loadMore() = FeedLoadMore;
  const factory FeedEvent.toggleLike(String postId) = FeedToggleLike;
  const factory FeedEvent.toggleSave(String postId) = FeedToggleSave;
  const factory FeedEvent.prependPost(Post post) = FeedPrependPost;
  const factory FeedEvent.removePost(String postId) = FeedRemovePost;
  const factory FeedEvent.changeFeedType(FeedType type) = FeedChangeFeedType;
}

/// Feed state
@freezed
class FeedState with _$FeedState {
  const factory FeedState({
    @Default([]) List<Post> posts,
    String? nextCursor,
    @Default(true) bool hasMore,
    @Default(false) bool isLoadingMore,
    @Default(FeedType.home) FeedType feedType,
    @Default(FeedStatus.initial) FeedStatus status,
    String? errorMessage,
  }) = _FeedState;
}

enum FeedStatus { initial, loading, loaded, error }
```

### 4.2 Feed BLoC

```dart
/// Feed state management
class FeedBloc extends Bloc<FeedEvent, FeedState> {
  final DemigramRepository _repository;

  FeedBloc(this._repository) : super(const FeedState()) {
    on<FeedLoadInitial>(_onLoadInitial);
    on<FeedRefresh>(_onRefresh);
    on<FeedLoadMore>(_onLoadMore);
    on<FeedToggleLike>(_onToggleLike);
    on<FeedToggleSave>(_onToggleSave);
    on<FeedPrependPost>(_onPrependPost);
    on<FeedRemovePost>(_onRemovePost);
    on<FeedChangeFeedType>(_onChangeFeedType);
  }

  Future<void> _onLoadInitial(
    FeedLoadInitial event,
    Emitter<FeedState> emit,
  ) async {
    emit(state.copyWith(status: FeedStatus.loading));
    try {
      final response = await _repository.getFeed(
        FeedRequest(type: state.feedType),
      );
      emit(state.copyWith(
        status: FeedStatus.loaded,
        posts: response.posts,
        nextCursor: response.nextCursor,
        hasMore: response.hasMore,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: FeedStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onRefresh(
    FeedRefresh event,
    Emitter<FeedState> emit,
  ) async {
    emit(state.copyWith(status: FeedStatus.loading));
    try {
      final response = await _repository.getFeed(
        FeedRequest(type: state.feedType),
      );
      emit(state.copyWith(
        status: FeedStatus.loaded,
        posts: response.posts,
        nextCursor: response.nextCursor,
        hasMore: response.hasMore,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: FeedStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onLoadMore(
    FeedLoadMore event,
    Emitter<FeedState> emit,
  ) async {
    if (!state.hasMore || state.isLoadingMore) return;

    emit(state.copyWith(isLoadingMore: true));

    try {
      final response = await _repository.getFeed(
        FeedRequest(
          type: state.feedType,
          cursor: state.nextCursor,
        ),
      );

      emit(state.copyWith(
        isLoadingMore: false,
        posts: [...state.posts, ...response.posts],
        nextCursor: response.nextCursor,
        hasMore: response.hasMore,
      ));
    } catch (e) {
      emit(state.copyWith(isLoadingMore: false));
    }
  }

  Future<void> _onToggleLike(
    FeedToggleLike event,
    Emitter<FeedState> emit,
  ) async {
    // Optimistic update
    final updatedPosts = state.posts.map((post) {
      if (post.id == event.postId) {
        final newIsLiked = !post.isLikedByMe;
        return post.copyWith(
          isLikedByMe: newIsLiked,
          likesCount: post.likesCount + (newIsLiked ? 1 : -1),
        );
      }
      return post;
    }).toList();

    emit(state.copyWith(posts: updatedPosts));

    // Fire API call
    try {
      await _repository.toggleLike(event.postId);
    } catch (_) {
      // Revert on error
      add(FeedToggleLike(event.postId));
    }
  }

  Future<void> _onToggleSave(
    FeedToggleSave event,
    Emitter<FeedState> emit,
  ) async {
    final updatedPosts = state.posts.map((post) {
      if (post.id == event.postId) {
        return post.copyWith(isSavedByMe: !post.isSavedByMe);
      }
      return post;
    }).toList();

    emit(state.copyWith(posts: updatedPosts));

    try {
      await _repository.toggleSave(event.postId);
    } catch (_) {
      add(FeedToggleSave(event.postId));
    }
  }

  void _onPrependPost(
    FeedPrependPost event,
    Emitter<FeedState> emit,
  ) {
    emit(state.copyWith(posts: [event.post, ...state.posts]));
  }

  void _onRemovePost(
    FeedRemovePost event,
    Emitter<FeedState> emit,
  ) {
    emit(state.copyWith(
      posts: state.posts.where((p) => p.id != event.postId).toList(),
    ));
  }

  void _onChangeFeedType(
    FeedChangeFeedType event,
    Emitter<FeedState> emit,
  ) {
    emit(state.copyWith(feedType: event.type));
    add(const FeedLoadInitial());
  }
}
```

### 4.3 Post Creation Cubit

```dart
/// Post creation state
@freezed
class PostCreationState with _$PostCreationState {
  const PostCreationState._();

  const factory PostCreationState({
    @Default([]) List<File> selectedImages,
    @Default('') String caption,
    @Default([]) List<String> hashtags,
    RecipeSummary? linkedRecipe,
    CookingResult? cookingResult,
    @Default(PostVisibility.public) PostVisibility visibility,
    @Default(false) bool isUploading,
    @Default(0) double uploadProgress,
    String? errorMessage,
  }) = _PostCreationState;

  bool get canPost => selectedImages.isNotEmpty && !isUploading;
  int get imagesCount => selectedImages.length;
}

class PostCreationCubit extends Cubit<PostCreationState> {
  final DemigramRepository _repository;

  PostCreationCubit(this._repository) : super(const PostCreationState());

  void addImages(List<File> images) {
    if (state.selectedImages.length + images.length > 10) {
      emit(state.copyWith(
        errorMessage: 'Максимум 10 изображений',
      ));
      return;
    }

    emit(state.copyWith(
      selectedImages: [...state.selectedImages, ...images],
      errorMessage: null,
    ));
  }

  void removeImage(int index) {
    final newImages = [...state.selectedImages];
    newImages.removeAt(index);
    emit(state.copyWith(selectedImages: newImages));
  }

  void reorderImages(int oldIndex, int newIndex) {
    final newImages = [...state.selectedImages];
    final image = newImages.removeAt(oldIndex);
    newImages.insert(newIndex, image);
    emit(state.copyWith(selectedImages: newImages));
  }

  void setCaption(String caption) {
    // Extract hashtags from caption
    final hashtagRegex = RegExp(r'#(\w+)');
    final matches = hashtagRegex.allMatches(caption);
    final hashtags = matches.map((m) => m.group(1)!).toList();

    emit(state.copyWith(
      caption: caption,
      hashtags: hashtags,
    ));
  }

  void linkRecipe(RecipeSummary? recipe) {
    emit(state.copyWith(linkedRecipe: recipe));
  }

  void setCookingResult(CookingResult? result) {
    emit(state.copyWith(cookingResult: result));
  }

  void setVisibility(PostVisibility visibility) {
    emit(state.copyWith(visibility: visibility));
  }

  Future<Post?> submit() async {
    if (!state.canPost) return null;

    emit(state.copyWith(isUploading: true, uploadProgress: 0));

    try {
      final post = await _repository.createPost(
        images: state.selectedImages,
        caption: state.caption.isEmpty ? null : state.caption,
        hashtags: state.hashtags,
        linkedRecipeId: state.linkedRecipe?.id,
        cookingResult: state.cookingResult,
        visibility: state.visibility,
        onProgress: (progress) {
          emit(state.copyWith(uploadProgress: progress));
        },
      );

      // Reset state after successful upload
      emit(const PostCreationState());

      return post;
    } catch (e) {
      emit(state.copyWith(
        isUploading: false,
        errorMessage: 'Не удалось опубликовать. Попробуйте еще раз.',
      ));
      return null;
    }
  }

  void reset() {
    emit(const PostCreationState());
  }

  void clearError() {
    emit(state.copyWith(errorMessage: null));
  }
}
```

---

## 5. UI Components

### 5.1 Screen Structure

```
demigram/
├── pages/
│   ├── feed_page.dart              # Main feed
│   ├── discover_page.dart          # Discover/explore
│   ├── post_detail_page.dart       # Single post view
│   ├── post_create_page.dart       # Create new post
│   ├── profile_page.dart           # User profile
│   ├── edit_profile_page.dart      # Edit profile
│   ├── followers_page.dart         # Followers list
│   ├── following_page.dart         # Following list
│   ├── notifications_page.dart     # Notifications
│   ├── search_page.dart            # Search users/posts
│   ├── hashtag_page.dart           # Posts by hashtag
│   └── saved_posts_page.dart       # Saved posts
├── widgets/
│   ├── feed/
│   │   ├── post_card.dart          # Post in feed
│   │   ├── post_header.dart        # Author info
│   │   ├── post_media.dart         # Image carousel
│   │   ├── post_actions.dart       # Like, comment, save
│   │   ├── post_caption.dart       # Caption with hashtags
│   │   ├── post_stats.dart         # Likes/comments count
│   │   └── feed_skeleton.dart      # Loading state
│   ├── comments/
│   │   ├── comment_list.dart       # Comments section
│   │   ├── comment_tile.dart       # Single comment
│   │   ├── comment_input.dart      # Add comment
│   │   └── reply_thread.dart       # Nested replies
│   ├── profile/
│   │   ├── profile_header.dart     # Avatar, stats, bio
│   │   ├── profile_tabs.dart       # Posts/liked tabs
│   │   ├── follow_button.dart      # Follow/unfollow
│   │   └── user_tile.dart          # User list item
│   ├── create/
│   │   ├── image_picker_grid.dart  # Select images
│   │   ├── image_reorder.dart      # Drag to reorder
│   │   ├── caption_input.dart      # With hashtag detection
│   │   ├── recipe_linker.dart      # Link recipe to post
│   │   ├── cooking_result_form.dart# Add cooking details
│   │   └── visibility_selector.dart# Public/followers/private
│   ├── notifications/
│   │   ├── notification_tile.dart  # Single notification
│   │   └── notification_badge.dart # Unread count
│   └── common/
│       ├── avatar.dart             # User avatar
│       ├── verified_badge.dart     # Verification tick
│       ├── hashtag_chip.dart       # Clickable hashtag
│       └── like_button.dart        # Animated like
└── blocs/
    ├── feed_bloc.dart
    ├── post_cubit.dart
    ├── comments_bloc.dart
    ├── profile_cubit.dart
    └── notifications_cubit.dart
```

### 5.2 Key Widget Specifications

#### Post Card Widget
```dart
/// Main post card in feed
class PostCard extends StatelessWidget {
  final Post post;
  final bool showFullCaption;
  final VoidCallback? onTap;
  final VoidCallback? onProfileTap;
  final VoidCallback? onCommentTap;

  // Structure:
  // ┌─────────────────────────────────────────┐
  // │  [Avatar] username · 2ч назад      [⋮] │  <- PostHeader
  // ├─────────────────────────────────────────┤
  // │                                         │
  // │           [Image Carousel]              │  <- PostMedia
  // │              • • ○ ○                    │
  // │                                         │
  // ├─────────────────────────────────────────┤
  // │  [❤️] [💬] [📤]               [🔖]     │  <- PostActions
  // ├─────────────────────────────────────────┤
  // │  125 отметок "Нравится"                 │  <- PostStats
  // ├─────────────────────────────────────────┤
  // │  username Вкуснейшая курочка в         │  <- PostCaption
  // │  аэрогриле! #курица #demiand           │
  // │  ... ещё                                │
  // ├─────────────────────────────────────────┤
  // │  Посмотреть все комментарии (12)       │
  // └─────────────────────────────────────────┘

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PostHeader(
          author: post.author,
          createdAt: post.createdAt,
          onProfileTap: onProfileTap,
          onMoreTap: () => _showPostOptions(context),
        ),
        PostMedia(
          media: post.media,
          onDoubleTap: () => context.read<FeedBloc>().add(FeedToggleLike(post.id)),
        ),
        PostActions(
          isLiked: post.isLikedByMe,
          isSaved: post.isSavedByMe,
          onLikeTap: () => context.read<FeedBloc>().add(FeedToggleLike(post.id)),
          onCommentTap: onCommentTap,
          onShareTap: () => _sharePost(context),
          onSaveTap: () => context.read<FeedBloc>().add(FeedToggleSave(post.id)),
        ),
        PostStats(
          likesCount: post.likesCount,
          onLikesTap: () => _showLikes(context),
        ),
        PostCaption(
          author: post.author,
          caption: post.caption,
          hashtags: post.hashtags,
          linkedRecipe: post.linkedRecipe,
          showFull: showFullCaption,
          onHashtagTap: (tag) => _openHashtag(context, tag),
          onRecipeTap: () => _openRecipe(context),
        ),
        if (post.commentsCount > 0)
          CommentsPreview(
            count: post.commentsCount,
            onTap: onCommentTap,
          ),
      ],
    );
  }
}
```

#### Like Button Widget (Animated)
```dart
/// Animated like button with haptic feedback
class LikeButton extends StatefulWidget {
  final bool isLiked;
  final VoidCallback onTap;
  final int? count;

  // Animation:
  // 1. Scale bounce on tap
  // 2. Particle explosion on like
  // 3. Color transition

  @override
  State<LikeButton> createState() => _LikeButtonState();
}

class _LikeButtonState extends State<LikeButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Icon(
              widget.isLiked ? Icons.favorite : Icons.favorite_border,
              color: widget.isLiked ? Colors.red : Colors.black87,
              size: 28,
            ),
          );
        },
      ),
    );
  }

  void _handleTap() {
    HapticFeedback.lightImpact();
    _controller.forward().then((_) => _controller.reverse());
    widget.onTap();
  }
}
```

#### Image Carousel Widget
```dart
/// Swipeable image carousel with zoom support
class PostMedia extends StatefulWidget {
  final List<PostMedia> media;
  final VoidCallback? onDoubleTap;

  // Features:
  // - Page view with indicators
  // - Double tap to like (with heart animation)
  // - Pinch to zoom
  // - Blur hash placeholder while loading

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: _calculateAspectRatio(),
      child: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: widget.media.length,
            onPageChanged: (index) => setState(() => _currentIndex = index),
            itemBuilder: (context, index) {
              final media = widget.media[index];
              return GestureDetector(
                onDoubleTap: () {
                  _showLikeAnimation();
                  widget.onDoubleTap?.call();
                },
                child: CachedNetworkImage(
                  imageUrl: media.url,
                  placeholder: (_, __) => BlurHashImage(media.blurHash),
                  fit: BoxFit.cover,
                ),
              );
            },
          ),
          if (widget.media.length > 1)
            Positioned(
              bottom: 8,
              left: 0,
              right: 0,
              child: PageIndicator(
                count: widget.media.length,
                currentIndex: _currentIndex,
              ),
            ),
          // Like animation overlay
          if (_showingLikeAnimation)
            Center(
              child: LikeAnimationOverlay(),
            ),
        ],
      ),
    );
  }
}
```

#### Profile Header Widget
```dart
/// User profile header with stats
class ProfileHeader extends StatelessWidget {
  final DemigramProfile profile;
  final VoidCallback onFollowTap;
  final VoidCallback? onFollowersTap;
  final VoidCallback? onFollowingTap;

  // Structure:
  // ┌─────────────────────────────────────────┐
  // │  [    Header Image / Gradient    ]      │
  // ├─────────────────────────────────────────┤
  // │  ┌──────┐                               │
  // │  │Avatar│  Display Name ✓               │
  // │  │  80  │  @username                    │
  // │  └──────┘                               │
  // │                                         │
  // │  Bio text goes here, can be multiple    │
  // │  lines with links and mentions          │
  // │                                         │
  // │  🍳 DEMIAND TISON                       │
  // │                                         │
  // │  ┌────────┬────────┬────────┐          │
  // │  │   42   │  1.2K  │   89   │          │
  // │  │постов  │подписч.│подписки│          │
  // │  └────────┴────────┴────────┘          │
  // │                                         │
  // │  [ Подписаться ] или [ Редактировать ]  │
  // └─────────────────────────────────────────┘
}
```

---

## 6. User Flows

### 6.1 Feed Browsing Flow

```
┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│    Feed     │────▶│    Post     │────▶│  Comments   │
│   (Scroll)  │     │   Detail    │     │   Sheet     │
└─────────────┘     └─────────────┘     └─────────────┘
      │                   │                    │
      │ Double Tap        │                    │
      ▼                   ▼                    ▼
┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│    Like     │     │   Profile   │     │   Reply     │
│  Animation  │     │    Page     │     │   Thread    │
└─────────────┘     └─────────────┘     └─────────────┘
```

### 6.2 Post Creation Flow

```
┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│   Select    │────▶│   Edit &    │────▶│   Review    │
│   Images    │     │   Caption   │     │  & Publish  │
└─────────────┘     └─────────────┘     └─────────────┘
                          │
                    ┌─────┴─────┐
                    │           │
              ┌─────┴────┐ ┌────┴─────┐
              │   Link   │ │  Cooking │
              │  Recipe  │ │  Result  │
              └──────────┘ └──────────┘
```

### 6.3 Profile Interaction Flow

```
┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│    Feed     │────▶│   Profile   │────▶│  Followers/ │
│  (Avatar)   │     │    Page     │     │  Following  │
└─────────────┘     └─────────────┘     └─────────────┘
                          │
                    ┌─────┴─────┐
                    │           │
              ┌─────┴────┐ ┌────┴─────┐
              │  Follow  │ │  View    │
              │  Toggle  │ │  Posts   │
              └──────────┘ └──────────┘
```

---

## 7. Real-time Features

### 7.1 WebSocket Events

```dart
/// WebSocket events for real-time updates
enum DemigramSocketEvent {
  // Engagement updates
  postLiked,
  postUnliked,
  commentAdded,
  commentDeleted,

  // Social updates
  newFollower,
  unfollowed,

  // Notifications
  newNotification,

  // Feed updates
  newPostFromFollowing,
}

/// WebSocket message handler
class DemigramSocketHandler {
  final WebSocketChannel _channel;
  final Ref _ref;

  void handleMessage(Map<String, dynamic> message) {
    final event = DemigramSocketEvent.values.byName(message['event']);

    switch (event) {
      case DemigramSocketEvent.postLiked:
        _handlePostLiked(message['data']);
        break;
      case DemigramSocketEvent.newNotification:
        _handleNewNotification(message['data']);
        break;
      // ... other cases
    }
  }

  void _handlePostLiked(Map<String, dynamic> data) {
    final postId = data['post_id'] as String;
    final likesCount = data['likes_count'] as int;

    // Update post in feed if visible
    _ref.read(feedProvider.notifier).updatePostLikes(postId, likesCount);
  }

  void _handleNewNotification(Map<String, dynamic> data) {
    final notification = SocialNotification.fromJson(data);
    _ref.read(notificationsProvider.notifier).addNotification(notification);
  }
}
```

### 7.2 Optimistic Updates Strategy

| Action | Optimistic Update | Rollback on Error |
|--------|-------------------|-------------------|
| Like | +1 count, toggle state | Revert both |
| Comment | Add to list | Remove from list |
| Follow | +1 followers, toggle state | Revert both |
| Save | Toggle saved state | Revert state |
| Delete post | Remove from feed | Add back |

---

## 8. Content Moderation

### 8.1 Moderation Flow

```
User Creates Post
       │
       ▼
┌──────────────┐
│  Auto-check  │ ──▶ Contains prohibited content? ──▶ Reject
│  (AI/Rules)  │                                        │
└──────────────┘                                        │
       │                                                │
       │ Pass                                           │
       ▼                                                │
┌──────────────┐                                        │
│   Publish    │                                        │
│  (Visible)   │                                        │
└──────────────┘                                        │
       │                                                │
       │ User Report                                    │
       ▼                                                │
┌──────────────┐                                        │
│   Manual     │ ──▶ Violation confirmed? ──────────────┘
│   Review     │              │
└──────────────┘              │
                              ▼
                      Hide Post + Warn User
```

### 8.2 Report Reasons

```dart
enum ReportReason {
  spam('Спам', 'Реклама или нежелательный контент'),
  inappropriate('Неприемлемый контент', 'Контент для взрослых или насилие'),
  harassment('Травля', 'Оскорбления или преследование'),
  misinformation('Ложная информация', 'Опасные советы или дезинформация'),
  intellectualProperty('Авторские права', 'Нарушение авторских прав'),
  other('Другое', 'Укажите причину');

  final String title;
  final String description;
  const ReportReason(this.title, this.description);
}
```

---

## 9. Analytics Events

```dart
abstract class DemigramAnalytics {
  // Feed events
  static void feedViewed(FeedType type);
  static void feedScrolled(int postsViewed);
  static void feedRefreshed(FeedType type);

  // Post events
  static void postViewed(String postId, String authorId);
  static void postLiked(String postId);
  static void postUnliked(String postId);
  static void postSaved(String postId);
  static void postShared(String postId, String shareMethod);
  static void postReported(String postId, ReportReason reason);

  // Comment events
  static void commentAdded(String postId, int commentLength);
  static void commentLiked(String commentId);
  static void replyAdded(String parentCommentId);

  // Creation events
  static void postCreationStarted();
  static void postCreationCompleted(int imagesCount, bool hasRecipeLink);
  static void postCreationAbandoned(String stage);

  // Profile events
  static void profileViewed(String username, bool isOwnProfile);
  static void followTapped(String targetUserId);
  static void unfollowTapped(String targetUserId);

  // Search events
  static void searchPerformed(String query, String type);
  static void hashtagTapped(String hashtag);

  // Navigation events
  static void tabSwitched(String fromTab, String toTab);
}
```

---

## 10. Image Processing

### 10.1 Upload Pipeline

```dart
/// Image processing before upload
class ImageProcessor {
  static const int maxWidth = 1080;
  static const int maxHeight = 1350;
  static const int quality = 85;
  static const int maxFileSize = 10 * 1024 * 1024; // 10MB

  Future<ProcessedImage> process(File image) async {
    // 1. Read EXIF for orientation
    final exif = await readExif(image);

    // 2. Correct orientation
    var processed = await correctOrientation(image, exif);

    // 3. Resize if needed
    processed = await resizeIfNeeded(processed, maxWidth, maxHeight);

    // 4. Compress
    processed = await compress(processed, quality);

    // 5. Generate blur hash for placeholder
    final blurHash = await generateBlurHash(processed);

    // 6. Generate thumbnail
    final thumbnail = await generateThumbnail(processed, 150);

    return ProcessedImage(
      file: processed,
      thumbnail: thumbnail,
      blurHash: blurHash,
      width: processed.width,
      height: processed.height,
    );
  }
}

class ProcessedImage {
  final File file;
  final File thumbnail;
  final BlurHash blurHash;
  final int width;
  final int height;

  double get aspectRatio => width / height;
}
```

### 10.2 CDN Integration

| Image Type | Resolution | Format | Cache TTL |
|------------|------------|--------|-----------|
| Original | Up to 1080px | WebP | 1 year |
| Thumbnail | 150px | WebP | 1 year |
| Feed | 600px | WebP | 1 week |
| Avatar | 80px, 200px | WebP | 1 day |

---

## 11. Testing Strategy

### 11.1 Unit Tests

```dart
void main() {
  group('FeedBloc', () {
    late FeedBloc bloc;
    late MockDemigramRepository mockRepository;

    setUp(() {
      mockRepository = MockDemigramRepository();
      bloc = FeedBloc(mockRepository);
    });

    blocTest<FeedBloc, FeedState>(
      'toggleLike performs optimistic update',
      build: () => bloc,
      seed: () => FeedState(
        status: FeedStatus.loaded,
        posts: [createMockPost(id: '1', isLikedByMe: false, likesCount: 10)],
      ),
      act: (bloc) => bloc.add(const FeedToggleLike('1')),
      expect: () => [
        predicate<FeedState>((state) {
          final post = state.posts.first;
          return post.isLikedByMe == true && post.likesCount == 11;
        }),
      ],
    );
  });

  group('PostCreationCubit', () {
    late PostCreationCubit cubit;
    late MockDemigramRepository mockRepository;

    setUp(() {
      mockRepository = MockDemigramRepository();
      cubit = PostCreationCubit(mockRepository);
    });

    test('extracts hashtags from caption', () {
      cubit.setCaption('Вкусная #курица в #аэрогриле #demiand');
      expect(cubit.state.hashtags, ['курица', 'аэрогриле', 'demiand']);
    });

    test('limits images to 10', () {
      // Add 8 images
      cubit.addImages(List.generate(8, (_) => File('test.jpg')));
      expect(cubit.state.imagesCount, 8);

      // Try to add 5 more (should fail)
      cubit.addImages(List.generate(5, (_) => File('test.jpg')));
      expect(cubit.state.imagesCount, 8);
      expect(cubit.state.errorMessage, isNotNull);
    });
  });
}
```

### 11.2 Widget Tests

```dart
void main() {
  testWidgets('PostCard shows like animation on double tap', (tester) async {
    final post = createMockPost(isLikedByMe: false);
    var likeToggled = false;

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<FeedBloc>(
          create: (_) => FeedBloc(MockDemigramRepository()),
          child: PostCard(
            post: post,
            onDoubleTap: () => likeToggled = true,
          ),
        ),
      ),
    );

    // Double tap on image
    await tester.tap(find.byType(PostMedia));
    await tester.tap(find.byType(PostMedia));
    await tester.pump();

    expect(likeToggled, true);
    expect(find.byType(LikeAnimationOverlay), findsOneWidget);
  });

  testWidgets('CommentInput mentions autocomplete', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<CommentsCubit>(
          create: (_) => CommentsCubit(MockDemigramRepository(), '1')
            ..loadUsers(mockUsers),
          child: CommentInput(postId: '1'),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), 'Thanks @jo');
    await tester.pump();

    expect(find.text('@john_cook'), findsOneWidget);
    expect(find.text('@joanna_chef'), findsOneWidget);
  });
}
```

---

## 12. Localization

```dart
abstract class DemigramStrings {
  // Feed
  static const String feed = 'Лента';
  static const String discover = 'Интересное';
  static const String following = 'Подписки';
  static const String saved = 'Сохраненное';

  // Post
  static const String likes = 'отметок "Нравится"';
  static const String comments = 'комментарии';
  static const String viewAllComments = 'Посмотреть все комментарии';
  static const String addComment = 'Добавьте комментарий...';
  static const String reply = 'Ответить';
  static const String viewReplies = 'Посмотреть ответы';

  // Actions
  static const String like = 'Нравится';
  static const String comment = 'Комментировать';
  static const String share = 'Поделиться';
  static const String save = 'Сохранить';
  static const String report = 'Пожаловаться';
  static const String delete = 'Удалить';
  static const String edit = 'Редактировать';

  // Profile
  static const String posts = 'публикации';
  static const String followers = 'подписчики';
  static const String followingCount = 'подписки';
  static const String follow = 'Подписаться';
  static const String unfollow = 'Отписаться';
  static const String editProfile = 'Редактировать профиль';

  // Post creation
  static const String newPost = 'Новая публикация';
  static const String selectImages = 'Выберите фото';
  static const String writeCaption = 'Добавьте описание...';
  static const String linkRecipe = 'Связать с рецептом';
  static const String addCookingResult = 'Добавить результат готовки';
  static const String publish = 'Опубликовать';

  // Notifications
  static const String notifications = 'Уведомления';
  static const String noNotifications = 'Нет уведомлений';

  // Errors
  static const String failedToLoad = 'Не удалось загрузить';
  static const String tryAgain = 'Попробовать снова';
  static const String noPostsYet = 'Пока нет публикаций';
  static const String cannotPostYet = 'Публикация по приглашениям';
  static const String requestInvite = 'Запросить приглашение';

  // Time
  static String timeAgo(Duration duration) {
    if (duration.inMinutes < 1) return 'только что';
    if (duration.inMinutes < 60) return '${duration.inMinutes} мин';
    if (duration.inHours < 24) return '${duration.inHours} ч';
    if (duration.inDays < 7) return '${duration.inDays} дн';
    return '${duration.inDays ~/ 7} нед';
  }
}
```

---

**Previous Module:** [02_ai_assistant.md](./02_ai_assistant.md)
**Next Module:** [04_iot_device_control.md](./04_iot_device_control.md)
