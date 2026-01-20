# Module 1: Recipe System

## Overview

The Recipe System is the core content module of the DEMIAND application, providing users with professionally developed recipes specifically optimized for air fryer cooking. This module serves as the foundation for other features like AI recommendations and social sharing.

---

## 1. Feature Requirements

### 1.1 Functional Requirements

| ID | Requirement | Priority |
|----|-------------|----------|
| RCP-001 | Display recipe catalog with categories | Must Have |
| RCP-002 | Search recipes by name/ingredients | Must Have |
| RCP-003 | Filter recipes by multiple criteria | Must Have |
| RCP-004 | Show recipe detail with steps | Must Have |
| RCP-005 | Step-by-step cooking mode with timer | Must Have |
| RCP-006 | Display nutrition information (KBJU) | Must Have |
| RCP-007 | Save recipes to favorites | Must Have |
| RCP-008 | Share recipe to Demigram | Should Have |
| RCP-009 | Send recipe settings to device | Should Have |
| RCP-010 | Portion calculator (scale ingredients) | Should Have |
| RCP-011 | Video playback for recipes | Nice to Have |
| RCP-012 | Offline recipe access | Nice to Have |
| RCP-013 | Recipe rating and reviews | Nice to Have |

### 1.2 Non-Functional Requirements

| ID | Requirement | Metric |
|----|-------------|--------|
| RCP-NFR-001 | Recipe list load time | < 2 seconds |
| RCP-NFR-002 | Image lazy loading | Progressive |
| RCP-NFR-003 | Offline cache | Last 50 viewed recipes |
| RCP-NFR-004 | Search response time | < 500ms |

---

## 2. Data Models

### 2.1 Recipe Entity

```dart
/// Core recipe entity representing a cooking recipe
/// optimized for air fryer preparation
class Recipe {
  final String id;
  final String title;
  final String description;
  final String slug;

  // Categorization
  final RecipeCategory category;
  final List<String> tags;
  final RecipeDifficulty difficulty;

  // Cooking parameters (air fryer specific)
  final int temperature;          // Celsius (30-230)
  final int cookingTime;          // Minutes (1-720)
  final CookingProgram? program;  // Preset program if applicable
  final HeatingMode heatingMode;  // Top, bottom, both

  // Nutrition per serving
  final NutritionInfo nutrition;
  final int servings;

  // Media
  final String coverImageUrl;
  final String? thumbnailUrl;
  final String? videoUrl;

  // Content
  final List<Ingredient> ingredients;
  final List<RecipeStep> steps;
  final List<String> chefTips;

  // Metadata
  final RecipeAuthor author;
  final DateTime createdAt;
  final DateTime? updatedAt;

  // Engagement
  final int likesCount;
  final int viewsCount;
  final int commentsCount;
  final double averageRating;

  // Device compatibility
  final List<DeviceModel> compatibleModels;
  final bool requiresAccessories;
  final List<String>? requiredAccessories;

  // User-specific (from API response)
  final bool? isFavorite;
  final bool? isLikedByUser;
  final DateTime? lastCookedAt;
}
```

### 2.2 Supporting Models

```dart
/// Recipe category enumeration
enum RecipeCategory {
  meat('Мясо', 'meat'),
  poultry('Птица', 'poultry'),
  fish('Рыба и морепродукты', 'fish'),
  vegetables('Овощи', 'vegetables'),
  bakery('Выпечка', 'bakery'),
  desserts('Десерты', 'desserts'),
  breakfast('Завтраки', 'breakfast'),
  snacks('Закуски', 'snacks'),
  soups('Супы', 'soups'),
  dehydration('Сушка/Дегидрация', 'dehydration'),
  semiFinished('Полуфабрикаты', 'semi_finished');

  final String displayName;
  final String apiValue;
  const RecipeCategory(this.displayName, this.apiValue);
}

/// Difficulty levels
enum RecipeDifficulty {
  easy('Легко', 1),
  medium('Средне', 2),
  hard('Сложно', 3);

  final String displayName;
  final int level;
  const RecipeDifficulty(this.displayName, this.level);
}

/// Heating mode for air fryer
enum HeatingMode {
  top('Верхний нагрев'),
  bottom('Нижний нагрев'),
  both('Оба ТЭНа'),
  convection('Конвекция');

  final String displayName;
  const HeatingMode(this.displayName);
}

/// Cooking program presets
enum CookingProgram {
  chicken('Курица', defaultTemp: 180, defaultTime: 25),
  chickenWings('Крылья', defaultTemp: 200, defaultTime: 20),
  chickenLegs('Ножки', defaultTemp: 180, defaultTime: 22),
  fish('Рыба', defaultTemp: 180, defaultTime: 15),
  meat('Мясо', defaultTemp: 200, defaultTime: 20),
  bacon('Бекон', defaultTemp: 200, defaultTime: 8),
  kebab('Шашлык', defaultTemp: 200, defaultTime: 15),
  frenchFries('Картофель фри', defaultTemp: 200, defaultTime: 20),
  pizza('Пицца', defaultTemp: 180, defaultTime: 8),
  toast('Тосты', defaultTemp: 180, defaultTime: 5),
  cookies('Печенье', defaultTemp: 160, defaultTime: 12),
  baking('Выпечка', defaultTemp: 170, defaultTime: 25),
  vegetables('Овощи', defaultTemp: 180, defaultTime: 15),
  popcorn('Попкорн', defaultTemp: 200, defaultTime: 5),
  yogurt('Йогурт', defaultTemp: 40, defaultTime: 480),
  dehydrate('Сушка', defaultTemp: 60, defaultTime: 360),
  defrost('Разморозка', defaultTemp: 50, defaultTime: 30),
  reheat('Подогрев', defaultTemp: 120, defaultTime: 10),
  custom('Ручной режим', defaultTemp: 180, defaultTime: 15);

  final String displayName;
  final int defaultTemp;
  final int defaultTime;
  const CookingProgram(this.displayName, {
    required this.defaultTemp,
    required this.defaultTime,
  });
}

/// Nutrition information per serving
class NutritionInfo {
  final double calories;     // kcal
  final double proteins;     // grams
  final double fats;         // grams
  final double carbohydrates;// grams
  final double? fiber;       // grams (optional)
  final double? sugar;       // grams (optional)
  final double? sodium;      // mg (optional)

  const NutritionInfo({
    required this.calories,
    required this.proteins,
    required this.fats,
    required this.carbohydrates,
    this.fiber,
    this.sugar,
    this.sodium,
  });

  /// Calculate for different serving count
  NutritionInfo forServings(int originalServings, int newServings) {
    final multiplier = newServings / originalServings;
    return NutritionInfo(
      calories: calories * multiplier,
      proteins: proteins * multiplier,
      fats: fats * multiplier,
      carbohydrates: carbohydrates * multiplier,
      fiber: fiber != null ? fiber! * multiplier : null,
      sugar: sugar != null ? sugar! * multiplier : null,
      sodium: sodium != null ? sodium! * multiplier : null,
    );
  }
}

/// Single ingredient with quantity
class Ingredient {
  final String id;
  final String name;
  final double quantity;
  final IngredientUnit unit;
  final String? notes;           // e.g., "мелко нарезанный"
  final bool isOptional;
  final String? substitution;    // alternative ingredient

  const Ingredient({
    required this.id,
    required this.name,
    required this.quantity,
    required this.unit,
    this.notes,
    this.isOptional = false,
    this.substitution,
  });

  /// Scale ingredient for different servings
  Ingredient scaled(double multiplier) {
    return Ingredient(
      id: id,
      name: name,
      quantity: quantity * multiplier,
      unit: unit,
      notes: notes,
      isOptional: isOptional,
      substitution: substitution,
    );
  }
}

/// Measurement units
enum IngredientUnit {
  gram('г', 'грамм'),
  kilogram('кг', 'килограмм'),
  milliliter('мл', 'миллилитр'),
  liter('л', 'литр'),
  piece('шт', 'штука'),
  tablespoon('ст.л.', 'столовая ложка'),
  teaspoon('ч.л.', 'чайная ложка'),
  cup('стакан', 'стакан'),
  pinch('щепотка', 'щепотка'),
  toTaste('по вкусу', 'по вкусу'),
  clove('зубчик', 'зубчик'),
  bunch('пучок', 'пучок'),
  slice('ломтик', 'ломтик');

  final String shortName;
  final String fullName;
  const IngredientUnit(this.shortName, this.fullName);
}

/// Recipe step with optional media and timing
class RecipeStep {
  final int order;
  final String instruction;
  final String? imageUrl;
  final String? videoTimestamp;  // e.g., "1:30" for video seek
  final int? durationMinutes;    // time for this step
  final int? temperature;        // if temp changes at this step
  final String? tip;             // chef's tip for this step
  final StepType type;

  const RecipeStep({
    required this.order,
    required this.instruction,
    this.imageUrl,
    this.videoTimestamp,
    this.durationMinutes,
    this.temperature,
    this.tip,
    this.type = StepType.instruction,
  });
}

/// Step types for visual differentiation
enum StepType {
  preparation,   // prep work before cooking
  instruction,   // regular cooking step
  timing,        // specific timing instruction
  checkpoint,    // check food status
  final_step,    // serving/finishing
}

/// Recipe author information
class RecipeAuthor {
  final String id;
  final String name;
  final String? avatarUrl;
  final bool isVerified;      // professional chef
  final bool isOfficial;      // DEMIAND team

  const RecipeAuthor({
    required this.id,
    required this.name,
    this.avatarUrl,
    this.isVerified = false,
    this.isOfficial = false,
  });
}

/// Device model compatibility
class DeviceModel {
  final String id;
  final String name;
  final String series;        // TISON, WAISON, SANDERS, etc.
  final bool hasWifi;
  final int maxTemperature;
  final int minTemperature;
  final List<CookingProgram> supportedPrograms;

  const DeviceModel({
    required this.id,
    required this.name,
    required this.series,
    required this.hasWifi,
    required this.maxTemperature,
    required this.minTemperature,
    required this.supportedPrograms,
  });
}
```

### 2.3 Filter & Search Models

```dart
/// Recipe filter criteria
class RecipeFilter {
  final List<RecipeCategory>? categories;
  final RecipeDifficulty? maxDifficulty;
  final int? maxCookingTime;        // minutes
  final int? maxCalories;           // per serving
  final List<String>? includeIngredients;
  final List<String>? excludeIngredients;
  final List<String>? tags;
  final DeviceModel? compatibleWith;
  final bool? favoritesOnly;
  final bool? hasVideo;
  final SortBy sortBy;
  final SortOrder sortOrder;

  const RecipeFilter({
    this.categories,
    this.maxDifficulty,
    this.maxCookingTime,
    this.maxCalories,
    this.includeIngredients,
    this.excludeIngredients,
    this.tags,
    this.compatibleWith,
    this.favoritesOnly,
    this.hasVideo,
    this.sortBy = SortBy.popular,
    this.sortOrder = SortOrder.descending,
  });

  RecipeFilter copyWith({...});

  Map<String, dynamic> toQueryParams();
}

enum SortBy {
  popular,      // by views/likes
  newest,       // by creation date
  quickest,     // by cooking time
  healthiest,   // by calories (ascending)
  rating,       // by average rating
  alphabetical, // by title
}

enum SortOrder { ascending, descending }

/// Search query with suggestions
class RecipeSearchQuery {
  final String query;
  final SearchType type;
  final List<String>? recentSearches;
  final List<String>? suggestions;

  const RecipeSearchQuery({
    required this.query,
    this.type = SearchType.all,
    this.recentSearches,
    this.suggestions,
  });
}

enum SearchType {
  all,          // search everything
  title,        // recipe titles only
  ingredients,  // ingredients only
  tags,         // tags only
}
```

---

## 3. API Contracts

### 3.1 Endpoints

```yaml
# Recipe API Endpoints

# List recipes with pagination and filters
GET /api/v1/recipes
  Query Parameters:
    - page: int (default: 1)
    - limit: int (default: 20, max: 50)
    - category: string[] (optional)
    - difficulty: string (optional)
    - max_time: int (optional, minutes)
    - max_calories: int (optional)
    - tags: string[] (optional)
    - ingredients: string[] (optional)
    - exclude_ingredients: string[] (optional)
    - device_model: string (optional)
    - favorites_only: bool (optional)
    - has_video: bool (optional)
    - sort_by: string (default: popular)
    - sort_order: string (default: desc)
    - search: string (optional)
  Response: PaginatedResponse<RecipeSummary>

# Get single recipe with full details
GET /api/v1/recipes/{id}
  Response: Recipe

# Get recipe by slug (for deep links)
GET /api/v1/recipes/slug/{slug}
  Response: Recipe

# Search recipes
GET /api/v1/recipes/search
  Query Parameters:
    - q: string (required)
    - type: string (all|title|ingredients|tags)
    - limit: int (default: 20)
  Response: SearchResponse<RecipeSummary>

# Get search suggestions (autocomplete)
GET /api/v1/recipes/search/suggestions
  Query Parameters:
    - q: string (required, min 2 chars)
  Response: List<SearchSuggestion>

# Get recipe categories with counts
GET /api/v1/recipes/categories
  Response: List<CategoryInfo>

# Get popular tags
GET /api/v1/recipes/tags
  Query Parameters:
    - limit: int (default: 20)
  Response: List<TagInfo>

# Toggle recipe favorite status
POST /api/v1/recipes/{id}/favorite
  Response: { is_favorite: bool }

# Like/unlike recipe
POST /api/v1/recipes/{id}/like
  Response: { is_liked: bool, likes_count: int }

# Get user's favorite recipes
GET /api/v1/users/me/favorites
  Query Parameters:
    - page: int
    - limit: int
  Response: PaginatedResponse<RecipeSummary>

# Get user's cooking history
GET /api/v1/users/me/history
  Query Parameters:
    - page: int
    - limit: int
  Response: PaginatedResponse<CookingHistoryItem>

# Log recipe as cooked
POST /api/v1/recipes/{id}/cooked
  Body: { servings: int, notes: string? }
  Response: { success: bool }

# Get related recipes
GET /api/v1/recipes/{id}/related
  Query Parameters:
    - limit: int (default: 6)
  Response: List<RecipeSummary>

# Get featured/promoted recipes
GET /api/v1/recipes/featured
  Response: List<RecipeSummary>
```

### 3.2 Response Models

```dart
/// Paginated API response wrapper
class PaginatedResponse<T> {
  final List<T> data;
  final PaginationMeta meta;

  const PaginatedResponse({
    required this.data,
    required this.meta,
  });
}

class PaginationMeta {
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final bool hasMorePages;

  const PaginationMeta({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    required this.hasMorePages,
  });
}

/// Lightweight recipe for lists
class RecipeSummary {
  final String id;
  final String title;
  final String slug;
  final String thumbnailUrl;
  final RecipeCategory category;
  final RecipeDifficulty difficulty;
  final int cookingTime;
  final int calories;
  final double rating;
  final int likesCount;
  final bool isFavorite;
  final bool hasVideo;

  const RecipeSummary({...});
}

/// Search suggestion item
class SearchSuggestion {
  final String text;
  final SuggestionType type;
  final String? recipeId;       // if type is recipe
  final String? categoryId;     // if type is category
  final int? resultCount;       // estimated results

  const SearchSuggestion({...});
}

enum SuggestionType {
  recipe,       // exact recipe match
  category,     // category suggestion
  ingredient,   // ingredient search
  query,        // general search term
}

/// Category with recipe count
class CategoryInfo {
  final RecipeCategory category;
  final int recipeCount;
  final String? iconUrl;

  const CategoryInfo({...});
}

/// Tag with usage count
class TagInfo {
  final String tag;
  final int usageCount;

  const TagInfo({...});
}

/// Cooking history entry
class CookingHistoryItem {
  final Recipe recipe;
  final DateTime cookedAt;
  final int servings;
  final String? notes;

  const CookingHistoryItem({...});
}
```

---

## 4. State Management (BLoC)

### 4.1 Recipe List BLoC

```dart
// Events
abstract class RecipeListEvent {}

class LoadRecipes extends RecipeListEvent {
  final RecipeFilter? filter;
  final bool refresh;
  LoadRecipes({this.filter, this.refresh = false});
}

class LoadMoreRecipes extends RecipeListEvent {}

class SearchRecipes extends RecipeListEvent {
  final String query;
  SearchRecipes(this.query);
}

class ApplyFilter extends RecipeListEvent {
  final RecipeFilter filter;
  ApplyFilter(this.filter);
}

class ClearFilter extends RecipeListEvent {}

class ToggleFavorite extends RecipeListEvent {
  final String recipeId;
  ToggleFavorite(this.recipeId);
}

// States
abstract class RecipeListState {}

class RecipeListInitial extends RecipeListState {}

class RecipeListLoading extends RecipeListState {}

class RecipeListLoaded extends RecipeListState {
  final List<RecipeSummary> recipes;
  final RecipeFilter? activeFilter;
  final bool hasMore;
  final bool isLoadingMore;

  RecipeListLoaded({
    required this.recipes,
    this.activeFilter,
    required this.hasMore,
    this.isLoadingMore = false,
  });

  RecipeListLoaded copyWith({...});
}

class RecipeListError extends RecipeListState {
  final String message;
  final RecipeFilter? lastFilter;
  RecipeListError(this.message, {this.lastFilter});
}

// BLoC
class RecipeListBloc extends Bloc<RecipeListEvent, RecipeListState> {
  final RecipeRepository _repository;
  final FavoritesRepository _favoritesRepository;

  RecipeFilter? _currentFilter;
  int _currentPage = 1;

  RecipeListBloc({
    required RecipeRepository repository,
    required FavoritesRepository favoritesRepository,
  }) : _repository = repository,
       _favoritesRepository = favoritesRepository,
       super(RecipeListInitial()) {
    on<LoadRecipes>(_onLoadRecipes);
    on<LoadMoreRecipes>(_onLoadMoreRecipes);
    on<SearchRecipes>(_onSearchRecipes);
    on<ApplyFilter>(_onApplyFilter);
    on<ClearFilter>(_onClearFilter);
    on<ToggleFavorite>(_onToggleFavorite);
  }

  Future<void> _onLoadRecipes(
    LoadRecipes event,
    Emitter<RecipeListState> emit,
  ) async {
    emit(RecipeListLoading());
    _currentFilter = event.filter;
    _currentPage = 1;

    try {
      final response = await _repository.getRecipes(
        filter: _currentFilter,
        page: _currentPage,
      );

      emit(RecipeListLoaded(
        recipes: response.data,
        activeFilter: _currentFilter,
        hasMore: response.meta.hasMorePages,
      ));
    } catch (e) {
      emit(RecipeListError(e.toString(), lastFilter: _currentFilter));
    }
  }

  Future<void> _onLoadMoreRecipes(
    LoadMoreRecipes event,
    Emitter<RecipeListState> emit,
  ) async {
    final currentState = state;
    if (currentState is! RecipeListLoaded || !currentState.hasMore) return;
    if (currentState.isLoadingMore) return;

    emit(currentState.copyWith(isLoadingMore: true));
    _currentPage++;

    try {
      final response = await _repository.getRecipes(
        filter: _currentFilter,
        page: _currentPage,
      );

      emit(RecipeListLoaded(
        recipes: [...currentState.recipes, ...response.data],
        activeFilter: _currentFilter,
        hasMore: response.meta.hasMorePages,
      ));
    } catch (e) {
      _currentPage--; // revert on error
      emit(currentState.copyWith(isLoadingMore: false));
    }
  }

  Future<void> _onToggleFavorite(
    ToggleFavorite event,
    Emitter<RecipeListState> emit,
  ) async {
    final currentState = state;
    if (currentState is! RecipeListLoaded) return;

    // Optimistic update
    final updatedRecipes = currentState.recipes.map((recipe) {
      if (recipe.id == event.recipeId) {
        return recipe.copyWith(isFavorite: !recipe.isFavorite);
      }
      return recipe;
    }).toList();

    emit(currentState.copyWith(recipes: updatedRecipes));

    try {
      await _favoritesRepository.toggleFavorite(event.recipeId);
    } catch (e) {
      // Revert on error
      emit(currentState);
    }
  }
}
```

### 4.2 Recipe Detail BLoC

```dart
// Events
abstract class RecipeDetailEvent {}

class LoadRecipeDetail extends RecipeDetailEvent {
  final String recipeId;
  LoadRecipeDetail(this.recipeId);
}

class LoadRecipeBySlug extends RecipeDetailEvent {
  final String slug;
  LoadRecipeBySlug(this.slug);
}

class ToggleRecipeFavorite extends RecipeDetailEvent {}

class LikeRecipe extends RecipeDetailEvent {}

class StartCookingMode extends RecipeDetailEvent {}

class NextCookingStep extends RecipeDetailEvent {}

class PreviousCookingStep extends RecipeDetailEvent {}

class CompleteCooking extends RecipeDetailEvent {
  final int servings;
  final String? notes;
  CompleteCooking({required this.servings, this.notes});
}

class UpdateServings extends RecipeDetailEvent {
  final int servings;
  UpdateServings(this.servings);
}

class SendToDevice extends RecipeDetailEvent {
  final String deviceId;
  SendToDevice(this.deviceId);
}

// States
abstract class RecipeDetailState {}

class RecipeDetailInitial extends RecipeDetailState {}

class RecipeDetailLoading extends RecipeDetailState {}

class RecipeDetailLoaded extends RecipeDetailState {
  final Recipe recipe;
  final int currentServings;
  final List<Ingredient> scaledIngredients;
  final bool isCookingMode;
  final int currentStepIndex;
  final List<Recipe> relatedRecipes;

  RecipeDetailLoaded({
    required this.recipe,
    required this.currentServings,
    required this.scaledIngredients,
    this.isCookingMode = false,
    this.currentStepIndex = 0,
    this.relatedRecipes = const [],
  });

  RecipeStep get currentStep => recipe.steps[currentStepIndex];
  bool get isFirstStep => currentStepIndex == 0;
  bool get isLastStep => currentStepIndex == recipe.steps.length - 1;
  double get progress => (currentStepIndex + 1) / recipe.steps.length;

  RecipeDetailLoaded copyWith({...});
}

class RecipeDetailError extends RecipeDetailState {
  final String message;
  RecipeDetailError(this.message);
}

// BLoC
class RecipeDetailBloc extends Bloc<RecipeDetailEvent, RecipeDetailState> {
  final RecipeRepository _repository;
  final FavoritesRepository _favoritesRepository;
  final DeviceRepository _deviceRepository;
  final CookingHistoryRepository _historyRepository;

  RecipeDetailBloc({
    required RecipeRepository repository,
    required FavoritesRepository favoritesRepository,
    required DeviceRepository deviceRepository,
    required CookingHistoryRepository historyRepository,
  }) : _repository = repository,
       _favoritesRepository = favoritesRepository,
       _deviceRepository = deviceRepository,
       _historyRepository = historyRepository,
       super(RecipeDetailInitial()) {
    on<LoadRecipeDetail>(_onLoadRecipeDetail);
    on<LoadRecipeBySlug>(_onLoadRecipeBySlug);
    on<ToggleRecipeFavorite>(_onToggleFavorite);
    on<LikeRecipe>(_onLikeRecipe);
    on<StartCookingMode>(_onStartCookingMode);
    on<NextCookingStep>(_onNextStep);
    on<PreviousCookingStep>(_onPreviousStep);
    on<CompleteCooking>(_onCompleteCooking);
    on<UpdateServings>(_onUpdateServings);
    on<SendToDevice>(_onSendToDevice);
  }

  Future<void> _onLoadRecipeDetail(
    LoadRecipeDetail event,
    Emitter<RecipeDetailState> emit,
  ) async {
    emit(RecipeDetailLoading());

    try {
      final recipe = await _repository.getRecipeById(event.recipeId);
      final relatedRecipes = await _repository.getRelatedRecipes(event.recipeId);

      emit(RecipeDetailLoaded(
        recipe: recipe,
        currentServings: recipe.servings,
        scaledIngredients: recipe.ingredients,
        relatedRecipes: relatedRecipes,
      ));
    } catch (e) {
      emit(RecipeDetailError(e.toString()));
    }
  }

  void _onUpdateServings(
    UpdateServings event,
    Emitter<RecipeDetailState> emit,
  ) {
    final currentState = state;
    if (currentState is! RecipeDetailLoaded) return;

    final multiplier = event.servings / currentState.recipe.servings;
    final scaledIngredients = currentState.recipe.ingredients
        .map((i) => i.scaled(multiplier))
        .toList();

    emit(currentState.copyWith(
      currentServings: event.servings,
      scaledIngredients: scaledIngredients,
    ));
  }

  void _onStartCookingMode(
    StartCookingMode event,
    Emitter<RecipeDetailState> emit,
  ) {
    final currentState = state;
    if (currentState is! RecipeDetailLoaded) return;

    emit(currentState.copyWith(
      isCookingMode: true,
      currentStepIndex: 0,
    ));
  }

  Future<void> _onSendToDevice(
    SendToDevice event,
    Emitter<RecipeDetailState> emit,
  ) async {
    final currentState = state;
    if (currentState is! RecipeDetailLoaded) return;

    await _deviceRepository.sendCookingCommand(
      deviceId: event.deviceId,
      command: CookingCommand(
        program: currentState.recipe.program ?? CookingProgram.custom,
        temperature: currentState.recipe.temperature,
        time: currentState.recipe.cookingTime,
      ),
    );
  }
}
```

### 4.3 Cooking Timer BLoC

```dart
// Events
abstract class CookingTimerEvent {}

class StartTimer extends CookingTimerEvent {
  final int durationSeconds;
  StartTimer(this.durationSeconds);
}

class PauseTimer extends CookingTimerEvent {}

class ResumeTimer extends CookingTimerEvent {}

class ResetTimer extends CookingTimerEvent {}

class _TimerTick extends CookingTimerEvent {
  final int remainingSeconds;
  _TimerTick(this.remainingSeconds);
}

// States
abstract class CookingTimerState {}

class CookingTimerInitial extends CookingTimerState {}

class CookingTimerRunning extends CookingTimerState {
  final int remainingSeconds;
  final int totalSeconds;

  CookingTimerRunning({
    required this.remainingSeconds,
    required this.totalSeconds,
  });

  double get progress => 1 - (remainingSeconds / totalSeconds);
  String get displayTime {
    final minutes = remainingSeconds ~/ 60;
    final seconds = remainingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}

class CookingTimerPaused extends CookingTimerState {
  final int remainingSeconds;
  final int totalSeconds;

  CookingTimerPaused({
    required this.remainingSeconds,
    required this.totalSeconds,
  });
}

class CookingTimerComplete extends CookingTimerState {}

// BLoC
class CookingTimerBloc extends Bloc<CookingTimerEvent, CookingTimerState> {
  Timer? _timer;
  final NotificationService _notificationService;
  final VibrationService _vibrationService;

  CookingTimerBloc({
    required NotificationService notificationService,
    required VibrationService vibrationService,
  }) : _notificationService = notificationService,
       _vibrationService = vibrationService,
       super(CookingTimerInitial()) {
    on<StartTimer>(_onStartTimer);
    on<PauseTimer>(_onPauseTimer);
    on<ResumeTimer>(_onResumeTimer);
    on<ResetTimer>(_onResetTimer);
    on<_TimerTick>(_onTimerTick);
  }

  void _onStartTimer(StartTimer event, Emitter<CookingTimerState> emit) {
    _timer?.cancel();

    emit(CookingTimerRunning(
      remainingSeconds: event.durationSeconds,
      totalSeconds: event.durationSeconds,
    ));

    _startTicking(event.durationSeconds, event.durationSeconds);
  }

  void _startTicking(int remaining, int total) {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final newRemaining = remaining - timer.tick;
      if (newRemaining <= 0) {
        timer.cancel();
        add(_TimerTick(0));
      } else {
        add(_TimerTick(newRemaining));
      }
    });
  }

  void _onTimerTick(_TimerTick event, Emitter<CookingTimerState> emit) {
    final currentState = state;

    if (event.remainingSeconds <= 0) {
      _timer?.cancel();
      _notificationService.showCookingComplete();
      _vibrationService.vibrate();
      emit(CookingTimerComplete());
    } else if (currentState is CookingTimerRunning) {
      emit(CookingTimerRunning(
        remainingSeconds: event.remainingSeconds,
        totalSeconds: currentState.totalSeconds,
      ));
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
```

---

## 5. Repository Layer

```dart
/// Abstract recipe repository interface
abstract class RecipeRepository {
  Future<PaginatedResponse<RecipeSummary>> getRecipes({
    RecipeFilter? filter,
    int page = 1,
    int limit = 20,
  });

  Future<Recipe> getRecipeById(String id);

  Future<Recipe> getRecipeBySlug(String slug);

  Future<List<RecipeSummary>> searchRecipes(String query, {int limit = 20});

  Future<List<SearchSuggestion>> getSearchSuggestions(String query);

  Future<List<CategoryInfo>> getCategories();

  Future<List<TagInfo>> getPopularTags({int limit = 20});

  Future<List<RecipeSummary>> getRelatedRecipes(String recipeId, {int limit = 6});

  Future<List<RecipeSummary>> getFeaturedRecipes();
}

/// Concrete implementation with caching
class RecipeRepositoryImpl implements RecipeRepository {
  final RecipeApiClient _apiClient;
  final RecipeCacheDataSource _cache;
  final NetworkInfo _networkInfo;

  RecipeRepositoryImpl({
    required RecipeApiClient apiClient,
    required RecipeCacheDataSource cache,
    required NetworkInfo networkInfo,
  }) : _apiClient = apiClient,
       _cache = cache,
       _networkInfo = networkInfo;

  @override
  Future<Recipe> getRecipeById(String id) async {
    // Check cache first
    final cached = await _cache.getRecipe(id);
    if (cached != null && !cached.isStale) {
      return cached.recipe;
    }

    // Fetch from API
    if (await _networkInfo.isConnected) {
      final recipe = await _apiClient.getRecipe(id);
      await _cache.cacheRecipe(recipe);
      return recipe;
    }

    // Return stale cache if offline
    if (cached != null) {
      return cached.recipe;
    }

    throw NoInternetException();
  }

  // ... other implementations
}

/// Favorites repository
abstract class FavoritesRepository {
  Future<bool> toggleFavorite(String recipeId);
  Future<List<String>> getFavoriteIds();
  Future<bool> isFavorite(String recipeId);
  Stream<Set<String>> watchFavorites();
}

/// Cooking history repository
abstract class CookingHistoryRepository {
  Future<void> logCooking(String recipeId, {int servings, String? notes});
  Future<PaginatedResponse<CookingHistoryItem>> getHistory({int page, int limit});
  Future<List<RecipeSummary>> getRecentlyCooked({int limit = 10});
}
```

---

## 6. UI Components

### 6.1 Screen Structure

```
recipes/
├── pages/
│   ├── recipe_list_page.dart        # Main recipe browsing
│   ├── recipe_detail_page.dart      # Full recipe view
│   ├── recipe_search_page.dart      # Search with suggestions
│   ├── recipe_filter_page.dart      # Filter bottom sheet
│   ├── cooking_mode_page.dart       # Step-by-step cooking
│   └── favorites_page.dart          # User favorites
├── widgets/
│   ├── recipe_card.dart             # Grid/list item
│   ├── recipe_card_skeleton.dart    # Loading placeholder
│   ├── category_chip.dart           # Category selector
│   ├── filter_chips.dart            # Active filter display
│   ├── ingredient_list.dart         # Ingredients with scaling
│   ├── nutrition_card.dart          # KBJU display
│   ├── step_card.dart               # Single cooking step
│   ├── cooking_timer.dart           # Circular timer widget
│   ├── portion_selector.dart        # Servings adjuster
│   ├── difficulty_badge.dart        # Easy/medium/hard
│   └── send_to_device_button.dart   # IoT integration
└── bloc/
    ├── recipe_list_bloc.dart
    ├── recipe_detail_bloc.dart
    ├── recipe_search_bloc.dart
    └── cooking_timer_bloc.dart
```

### 6.2 Key Widget Specifications

#### RecipeCard Widget
```dart
/// Recipe card for grid/list display
class RecipeCard extends StatelessWidget {
  final RecipeSummary recipe;
  final VoidCallback onTap;
  final VoidCallback onFavoriteToggle;
  final RecipeCardStyle style;

  // Variants
  enum RecipeCardStyle {
    grid,       // Square card for grid view
    horizontal, // Wide card for list view
    featured,   // Large card for carousel
    compact,    // Small card for suggestions
  }

  // Structure:
  // ┌─────────────────────────┐
  // │      Cover Image        │
  // │   ┌─────┐      ❤️ 125   │
  // │   │ 🎬  │               │
  // │   └─────┘               │
  // ├─────────────────────────┤
  // │ Recipe Title            │
  // │ ⏱️ 25 мин  🔥 Easy      │
  // │ 245 ккал                │
  // │ ⭐ 4.8  ♡               │
  // └─────────────────────────┘
}
```

#### CookingTimer Widget
```dart
/// Circular cooking timer with progress
class CookingTimer extends StatelessWidget {
  final int remainingSeconds;
  final int totalSeconds;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onReset;
  final bool isPaused;

  // Visual structure:
  //        ┌────────────┐
  //       /              \
  //      │    12:45      │   <- Time display
  //      │   remaining   │
  //       \              /
  //        └────────────┘
  //           Progress ring with gradient
  //
  //    [Pause]  [Reset]  [+1 min]
}
```

#### IngredientList Widget
```dart
/// Scalable ingredient list with checkboxes
class IngredientList extends StatelessWidget {
  final List<Ingredient> ingredients;
  final int originalServings;
  final int currentServings;
  final Set<String> checkedIds;
  final Function(String) onToggleCheck;

  // Structure:
  // ┌─────────────────────────────────┐
  // │ Ингредиенты (на 4 порции)   [-][+]
  // ├─────────────────────────────────┤
  // │ ☑️ Куриное филе      500 г     │
  // │ ☐  Картофель         400 г     │
  // │ ☐  Чеснок            3 зубчика │
  // │ ☐  Оливковое масло   2 ст.л.   │
  // │ ☐  Соль              по вкусу  │
  // └─────────────────────────────────┘
}
```

#### NutritionCard Widget
```dart
/// KBJU nutrition display
class NutritionCard extends StatelessWidget {
  final NutritionInfo nutrition;
  final int servings;

  // Structure:
  // ┌─────────────────────────────────┐
  // │ Пищевая ценность (на порцию)   │
  // ├────────┬────────┬────────┬─────┤
  // │  245   │   32   │   8    │  12 │
  // │  ккал  │ белки  │  жиры  │углев│
  // └────────┴────────┴────────┴─────┘
}
```

---

## 7. User Flows

### 7.1 Browse & Cook Flow

```
┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│   Home      │────▶│  Recipes    │────▶│  Recipe     │
│   Screen    │     │   List      │     │  Detail     │
└─────────────┘     └─────────────┘     └─────────────┘
                           │                   │
                           │                   ▼
                    ┌──────┴──────┐     ┌─────────────┐
                    │   Filter    │     │  Cooking    │
                    │   Sheet     │     │   Mode      │
                    └─────────────┘     └─────────────┘
                                               │
                                               ▼
                                        ┌─────────────┐
                                        │  Complete   │
                                        │   Screen    │
                                        └─────────────┘
```

### 7.2 Search Flow

```
┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│   Search    │────▶│  Search     │────▶│  Results    │
│   Input     │     │ Suggestions │     │   List      │
└─────────────┘     └─────────────┘     └─────────────┘
      │                                        │
      │    ┌─────────────┐                    │
      └───▶│   Recent    │                    │
           │  Searches   │                    │
           └─────────────┘                    │
                                              ▼
                                       ┌─────────────┐
                                       │   Recipe    │
                                       │   Detail    │
                                       └─────────────┘
```

### 7.3 Send to Device Flow

```
┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│   Recipe    │────▶│  Select     │────▶│  Confirm    │
│   Detail    │     │  Device     │     │  Settings   │
└─────────────┘     └─────────────┘     └─────────────┘
                                               │
                                               ▼
                                        ┌─────────────┐
                                        │  Device     │
                                        │  Control    │
                                        └─────────────┘
```

---

## 8. Error Handling

### 8.1 Error Types

```dart
/// Recipe-specific exceptions
class RecipeException implements Exception {
  final String message;
  final String? code;
  RecipeException(this.message, {this.code});
}

class RecipeNotFoundException extends RecipeException {
  RecipeNotFoundException(String recipeId)
    : super('Recipe not found: $recipeId', code: 'RECIPE_NOT_FOUND');
}

class RecipeLoadException extends RecipeException {
  RecipeLoadException(String message)
    : super(message, code: 'RECIPE_LOAD_ERROR');
}

class InvalidFilterException extends RecipeException {
  InvalidFilterException(String message)
    : super(message, code: 'INVALID_FILTER');
}
```

### 8.2 Error UI States

| Error Type | User Message | Action |
|------------|--------------|--------|
| Network error | "Нет подключения к интернету" | Retry button, show cached |
| Recipe not found | "Рецепт не найден" | Back button |
| Empty search | "Ничего не найдено" | Suggest alternatives |
| Filter no results | "Нет рецептов по заданным фильтрам" | Clear filters button |
| Server error | "Что-то пошло не так" | Retry button |

---

## 9. Caching Strategy

### 9.1 Cache Layers

| Data Type | Storage | TTL | Max Size |
|-----------|---------|-----|----------|
| Recipe list | Memory | 5 min | 100 items |
| Recipe detail | SQLite | 24 hours | 200 recipes |
| Categories | Memory | 1 hour | All |
| Search history | SQLite | Forever | 50 items |
| Images | Disk | 7 days | 100 MB |

### 9.2 Cache Implementation

```dart
/// Recipe cache data source
class RecipeCacheDataSource {
  final Database _db;
  final MemoryCache _memoryCache;

  Future<CachedRecipe?> getRecipe(String id) async {
    // Check memory first
    final memory = _memoryCache.get<Recipe>('recipe_$id');
    if (memory != null) {
      return CachedRecipe(recipe: memory, isStale: false);
    }

    // Check SQLite
    final row = await _db.query(
      'recipes',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (row.isEmpty) return null;

    final recipe = Recipe.fromJson(row.first);
    final cachedAt = DateTime.parse(row.first['cached_at'] as String);
    final isStale = DateTime.now().difference(cachedAt).inHours > 24;

    // Promote to memory cache
    _memoryCache.set('recipe_$id', recipe);

    return CachedRecipe(recipe: recipe, isStale: isStale);
  }

  Future<void> cacheRecipe(Recipe recipe) async {
    _memoryCache.set('recipe_${recipe.id}', recipe);

    await _db.insert(
      'recipes',
      {
        ...recipe.toJson(),
        'cached_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}

class CachedRecipe {
  final Recipe recipe;
  final bool isStale;

  CachedRecipe({required this.recipe, required this.isStale});
}
```

---

## 10. Testing Strategy

### 10.1 Unit Tests

```dart
// Recipe BLoC tests
void main() {
  group('RecipeListBloc', () {
    late RecipeListBloc bloc;
    late MockRecipeRepository mockRepository;

    setUp(() {
      mockRepository = MockRecipeRepository();
      bloc = RecipeListBloc(repository: mockRepository);
    });

    blocTest<RecipeListBloc, RecipeListState>(
      'emits [Loading, Loaded] when LoadRecipes is added',
      build: () {
        when(() => mockRepository.getRecipes(page: 1))
            .thenAnswer((_) async => mockPaginatedResponse);
        return bloc;
      },
      act: (bloc) => bloc.add(LoadRecipes()),
      expect: () => [
        RecipeListLoading(),
        isA<RecipeListLoaded>()
            .having((s) => s.recipes.length, 'recipes count', 10)
            .having((s) => s.hasMore, 'hasMore', true),
      ],
    );

    blocTest<RecipeListBloc, RecipeListState>(
      'performs optimistic update on ToggleFavorite',
      seed: () => RecipeListLoaded(
        recipes: [mockRecipe.copyWith(isFavorite: false)],
        hasMore: false,
      ),
      build: () => bloc,
      act: (bloc) => bloc.add(ToggleFavorite(mockRecipe.id)),
      expect: () => [
        isA<RecipeListLoaded>()
            .having((s) => s.recipes.first.isFavorite, 'isFavorite', true),
      ],
    );
  });
}
```

### 10.2 Widget Tests

```dart
void main() {
  group('RecipeCard', () {
    testWidgets('displays recipe information correctly', (tester) async {
      final recipe = RecipeSummary(
        id: '1',
        title: 'Курица с картошкой',
        cookingTime: 25,
        calories: 245,
        difficulty: RecipeDifficulty.easy,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: RecipeCard(
            recipe: recipe,
            onTap: () {},
            onFavoriteToggle: () {},
          ),
        ),
      );

      expect(find.text('Курица с картошкой'), findsOneWidget);
      expect(find.text('25 мин'), findsOneWidget);
      expect(find.text('245 ккал'), findsOneWidget);
    });

    testWidgets('calls onFavoriteToggle when heart tapped', (tester) async {
      var called = false;

      await tester.pumpWidget(
        MaterialApp(
          home: RecipeCard(
            recipe: mockRecipe,
            onTap: () {},
            onFavoriteToggle: () => called = true,
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.favorite_border));
      expect(called, isTrue);
    });
  });
}
```

---

## 11. Performance Considerations

### 11.1 Image Optimization

- Use `cached_network_image` with placeholder
- Serve WebP format from CDN
- Multiple resolutions: thumbnail (150px), card (300px), detail (600px), full (1200px)
- Lazy load images below fold
- Preload next page images

### 11.2 List Performance

- Use `ListView.builder` for infinite scroll
- Implement `AutomaticKeepAliveClientMixin` for preserving scroll position
- Use `const` constructors where possible
- Debounce search input (300ms)
- Paginate with 20 items per page

### 11.3 State Management

- Use `Equatable` for proper state comparison
- Avoid rebuilding entire lists on single item changes
- Use `BlocSelector` for fine-grained rebuilds

---

## 12. Localization

```dart
// Recipe-related strings (Russian)
abstract class RecipeStrings {
  static const String recipes = 'Рецепты';
  static const String search = 'Поиск рецептов';
  static const String filters = 'Фильтры';
  static const String categories = 'Категории';
  static const String ingredients = 'Ингредиенты';
  static const String steps = 'Шаги приготовления';
  static const String nutrition = 'Пищевая ценность';
  static const String cookingTime = 'Время приготовления';
  static const String servings = 'Порции';
  static const String difficulty = 'Сложность';
  static const String easy = 'Легко';
  static const String medium = 'Средне';
  static const String hard = 'Сложно';
  static const String startCooking = 'Начать готовить';
  static const String sendToDevice = 'Отправить на устройство';
  static const String addToFavorites = 'В избранное';
  static const String share = 'Поделиться';
  static const String noRecipesFound = 'Рецепты не найдены';
  static const String clearFilters = 'Сбросить фильтры';
  static const String minutes = 'мин';
  static const String calories = 'ккал';
  static const String proteins = 'белки';
  static const String fats = 'жиры';
  static const String carbs = 'углеводы';
}
```

---

**Next Module:** [02_ai_assistant.md](./02_ai_assistant.md)
