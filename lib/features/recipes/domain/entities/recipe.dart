import 'package:demiand_ai/features/recipes/domain/entities/ingredient.dart';
import 'package:equatable/equatable.dart';

/// Represents a cooking recipe
class Recipe extends Equatable {
  /// Creates a Recipe
  const Recipe({
    required this.id,
    required this.title,
    required this.description,
    required this.ingredients,
    required this.steps,
    required this.prepTime,
    required this.cookTime,
    required this.servings,
    required this.difficulty,
    this.imageUrl,
    this.videoUrl,
    this.authorId,
    this.authorName,
    this.authorAvatarUrl,
    this.category,
    this.cuisine,
    this.tags = const [],
    this.nutritionInfo,
    this.rating = 0.0,
    this.reviewCount = 0,
    this.isFavorite = false,
    this.createdAt,
    this.updatedAt,
  });

  /// Unique identifier
  final String id;

  /// Recipe title
  final String title;

  /// Recipe description
  final String description;

  /// List of ingredients
  final List<Ingredient> ingredients;

  /// Cooking steps
  final List<RecipeStep> steps;

  /// Preparation time in minutes
  final int prepTime;

  /// Cooking time in minutes
  final int cookTime;

  /// Number of servings
  final int servings;

  /// Difficulty level
  final RecipeDifficulty difficulty;

  /// Main image URL
  final String? imageUrl;

  /// Video tutorial URL
  final String? videoUrl;

  /// ID of the recipe author
  final String? authorId;

  /// Name of the recipe author
  final String? authorName;

  /// Author's avatar URL
  final String? authorAvatarUrl;

  /// Recipe category
  final RecipeCategory? category;

  /// Cuisine type
  final String? cuisine;

  /// Recipe tags
  final List<String> tags;

  /// Nutrition information
  final NutritionInfo? nutritionInfo;

  /// Average rating (0-5)
  final double rating;

  /// Number of reviews
  final int reviewCount;

  /// Whether user has favorited this recipe
  final bool isFavorite;

  /// When the recipe was created
  final DateTime? createdAt;

  /// When the recipe was last updated
  final DateTime? updatedAt;

  /// Total time in minutes
  int get totalTime => prepTime + cookTime;

  /// Formatted prep time
  String get formattedPrepTime => _formatTime(prepTime);

  /// Formatted cook time
  String get formattedCookTime => _formatTime(cookTime);

  /// Formatted total time
  String get formattedTotalTime => _formatTime(totalTime);

  String _formatTime(int minutes) {
    if (minutes < 60) {
      return '$minutes min';
    }
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    if (mins == 0) {
      return '$hours hr';
    }
    return '$hours hr $mins min';
  }

  /// Creates a copy with updated fields
  Recipe copyWith({
    String? id,
    String? title,
    String? description,
    List<Ingredient>? ingredients,
    List<RecipeStep>? steps,
    int? prepTime,
    int? cookTime,
    int? servings,
    RecipeDifficulty? difficulty,
    String? imageUrl,
    String? videoUrl,
    String? authorId,
    String? authorName,
    String? authorAvatarUrl,
    RecipeCategory? category,
    String? cuisine,
    List<String>? tags,
    NutritionInfo? nutritionInfo,
    double? rating,
    int? reviewCount,
    bool? isFavorite,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Recipe(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      ingredients: ingredients ?? this.ingredients,
      steps: steps ?? this.steps,
      prepTime: prepTime ?? this.prepTime,
      cookTime: cookTime ?? this.cookTime,
      servings: servings ?? this.servings,
      difficulty: difficulty ?? this.difficulty,
      imageUrl: imageUrl ?? this.imageUrl,
      videoUrl: videoUrl ?? this.videoUrl,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      authorAvatarUrl: authorAvatarUrl ?? this.authorAvatarUrl,
      category: category ?? this.category,
      cuisine: cuisine ?? this.cuisine,
      tags: tags ?? this.tags,
      nutritionInfo: nutritionInfo ?? this.nutritionInfo,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        ingredients,
        steps,
        prepTime,
        cookTime,
        servings,
        difficulty,
        imageUrl,
        videoUrl,
        authorId,
        authorName,
        authorAvatarUrl,
        category,
        cuisine,
        tags,
        nutritionInfo,
        rating,
        reviewCount,
        isFavorite,
        createdAt,
        updatedAt,
      ];
}

/// A step in a recipe
class RecipeStep extends Equatable {
  /// Creates a RecipeStep
  const RecipeStep({
    required this.stepNumber,
    required this.instruction,
    this.imageUrl,
    this.duration,
    this.timerRequired = false,
    this.deviceAction,
  });

  /// Step number (1-indexed)
  final int stepNumber;

  /// Instruction text
  final String instruction;

  /// Optional image for this step
  final String? imageUrl;

  /// Duration in minutes if this step has timing
  final int? duration;

  /// Whether a timer is needed
  final bool timerRequired;

  /// Action to send to a connected device
  final DeviceAction? deviceAction;

  @override
  List<Object?> get props => [
        stepNumber,
        instruction,
        imageUrl,
        duration,
        timerRequired,
        deviceAction,
      ];
}

/// Action to send to a smart device
class DeviceAction extends Equatable {
  /// Creates a DeviceAction
  const DeviceAction({
    required this.deviceType,
    required this.action,
    this.temperature,
    this.duration,
    this.parameters,
  });

  /// Type of device (e.g., "oven", "stovetop")
  final String deviceType;

  /// Action to perform (e.g., "preheat", "setTemperature")
  final String action;

  /// Temperature setting
  final int? temperature;

  /// Duration in minutes
  final int? duration;

  /// Additional parameters
  final Map<String, dynamic>? parameters;

  @override
  List<Object?> get props => [
        deviceType,
        action,
        temperature,
        duration,
        parameters,
      ];
}

/// Recipe difficulty levels
enum RecipeDifficulty {
  /// Easy - beginner friendly
  easy,

  /// Medium - some cooking experience needed
  medium,

  /// Hard - advanced techniques required
  hard,

  /// Expert - professional level
  expert,
}

/// Extension for difficulty properties
extension RecipeDifficultyExtension on RecipeDifficulty {
  /// Display name
  String get displayName {
    switch (this) {
      case RecipeDifficulty.easy:
        return 'Easy';
      case RecipeDifficulty.medium:
        return 'Medium';
      case RecipeDifficulty.hard:
        return 'Hard';
      case RecipeDifficulty.expert:
        return 'Expert';
    }
  }

  /// Icon name
  String get iconName {
    switch (this) {
      case RecipeDifficulty.easy:
        return 'sentiment_satisfied';
      case RecipeDifficulty.medium:
        return 'sentiment_neutral';
      case RecipeDifficulty.hard:
        return 'sentiment_dissatisfied';
      case RecipeDifficulty.expert:
        return 'local_fire_department';
    }
  }
}

/// Recipe categories
enum RecipeCategory {
  /// Breakfast recipes
  breakfast,

  /// Lunch recipes
  lunch,

  /// Dinner recipes
  dinner,

  /// Appetizers and starters
  appetizer,

  /// Main courses
  mainCourse,

  /// Side dishes
  sideDish,

  /// Desserts
  dessert,

  /// Snacks
  snack,

  /// Beverages
  beverage,

  /// Salads
  salad,

  /// Soups
  soup,

  /// Bread and baked goods
  bread,

  /// Sauce and condiments
  sauce,
}

/// Extension for category properties
extension RecipeCategoryExtension on RecipeCategory {
  /// Display name
  String get displayName {
    switch (this) {
      case RecipeCategory.breakfast:
        return 'Breakfast';
      case RecipeCategory.lunch:
        return 'Lunch';
      case RecipeCategory.dinner:
        return 'Dinner';
      case RecipeCategory.appetizer:
        return 'Appetizer';
      case RecipeCategory.mainCourse:
        return 'Main Course';
      case RecipeCategory.sideDish:
        return 'Side Dish';
      case RecipeCategory.dessert:
        return 'Dessert';
      case RecipeCategory.snack:
        return 'Snack';
      case RecipeCategory.beverage:
        return 'Beverage';
      case RecipeCategory.salad:
        return 'Salad';
      case RecipeCategory.soup:
        return 'Soup';
      case RecipeCategory.bread:
        return 'Bread';
      case RecipeCategory.sauce:
        return 'Sauce';
    }
  }
}

/// Nutrition information for a recipe
class NutritionInfo extends Equatable {
  /// Creates NutritionInfo
  const NutritionInfo({
    required this.calories,
    this.protein,
    this.carbohydrates,
    this.fat,
    this.fiber,
    this.sugar,
    this.sodium,
    this.servingSize,
  });

  /// Calories per serving
  final int calories;

  /// Protein in grams
  final double? protein;

  /// Carbohydrates in grams
  final double? carbohydrates;

  /// Fat in grams
  final double? fat;

  /// Fiber in grams
  final double? fiber;

  /// Sugar in grams
  final double? sugar;

  /// Sodium in milligrams
  final int? sodium;

  /// Serving size description
  final String? servingSize;

  @override
  List<Object?> get props => [
        calories,
        protein,
        carbohydrates,
        fat,
        fiber,
        sugar,
        sodium,
        servingSize,
      ];
}
