import 'package:demiand_ai/features/recipes/data/models/ingredient_model.dart';
import 'package:demiand_ai/features/recipes/domain/entities/ingredient.dart';
import 'package:demiand_ai/features/recipes/domain/entities/recipe.dart';

/// Data model for Recipe with JSON serialization
class RecipeModel extends Recipe {
  /// Creates a RecipeModel
  const RecipeModel({
    required super.id,
    required super.title,
    required super.description,
    required super.ingredients,
    required super.steps,
    required super.prepTime,
    required super.cookTime,
    required super.servings,
    required super.difficulty,
    super.imageUrl,
    super.videoUrl,
    super.authorId,
    super.authorName,
    super.authorAvatarUrl,
    super.category,
    super.cuisine,
    super.tags,
    super.nutritionInfo,
    super.rating,
    super.reviewCount,
    super.isFavorite,
    super.createdAt,
    super.updatedAt,
  });

  /// Creates a RecipeModel from JSON
  factory RecipeModel.fromJson(Map<String, dynamic> json) {
    return RecipeModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      ingredients: (json['ingredients'] as List<dynamic>)
          .map((e) => IngredientModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      steps: (json['steps'] as List<dynamic>)
          .map((e) => RecipeStepModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      prepTime: json['prep_time'] as int,
      cookTime: json['cook_time'] as int,
      servings: json['servings'] as int,
      difficulty: _parseDifficulty(json['difficulty'] as String),
      imageUrl: json['image_url'] as String?,
      videoUrl: json['video_url'] as String?,
      authorId: json['author_id'] as String?,
      authorName: json['author_name'] as String?,
      authorAvatarUrl: json['author_avatar_url'] as String?,
      category: json['category'] != null
          ? _parseCategory(json['category'] as String)
          : null,
      cuisine: json['cuisine'] as String?,
      tags: (json['tags'] as List<dynamic>?)?.cast<String>() ?? const [],
      nutritionInfo: json['nutrition_info'] != null
          ? NutritionInfoModel.fromJson(
              json['nutrition_info'] as Map<String, dynamic>,
            )
          : null,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: json['review_count'] as int? ?? 0,
      isFavorite: json['is_favorite'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  /// Creates a RecipeModel from entity
  factory RecipeModel.fromEntity(Recipe entity) {
    return RecipeModel(
      id: entity.id,
      title: entity.title,
      description: entity.description,
      ingredients: entity.ingredients
          .map((e) => IngredientModel.fromEntity(e))
          .toList(),
      steps: entity.steps.map((e) => RecipeStepModel.fromEntity(e)).toList(),
      prepTime: entity.prepTime,
      cookTime: entity.cookTime,
      servings: entity.servings,
      difficulty: entity.difficulty,
      imageUrl: entity.imageUrl,
      videoUrl: entity.videoUrl,
      authorId: entity.authorId,
      authorName: entity.authorName,
      authorAvatarUrl: entity.authorAvatarUrl,
      category: entity.category,
      cuisine: entity.cuisine,
      tags: entity.tags,
      nutritionInfo: entity.nutritionInfo != null
          ? NutritionInfoModel.fromEntity(entity.nutritionInfo!)
          : null,
      rating: entity.rating,
      reviewCount: entity.reviewCount,
      isFavorite: entity.isFavorite,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  /// Converts to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'ingredients': ingredients
          .map((e) => IngredientModel.fromEntity(e).toJson())
          .toList(),
      'steps':
          steps.map((e) => RecipeStepModel.fromEntity(e).toJson()).toList(),
      'prep_time': prepTime,
      'cook_time': cookTime,
      'servings': servings,
      'difficulty': difficulty.name,
      'image_url': imageUrl,
      'video_url': videoUrl,
      'author_id': authorId,
      'author_name': authorName,
      'author_avatar_url': authorAvatarUrl,
      'category': category?.name,
      'cuisine': cuisine,
      'tags': tags,
      'nutrition_info': nutritionInfo != null
          ? NutritionInfoModel.fromEntity(nutritionInfo!).toJson()
          : null,
      'rating': rating,
      'review_count': reviewCount,
      'is_favorite': isFavorite,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  static RecipeDifficulty _parseDifficulty(String value) {
    return RecipeDifficulty.values.firstWhere(
      (e) => e.name == value,
      orElse: () => RecipeDifficulty.medium,
    );
  }

  static RecipeCategory _parseCategory(String value) {
    return RecipeCategory.values.firstWhere(
      (e) => e.name == value,
      orElse: () => RecipeCategory.mainCourse,
    );
  }
}

/// Data model for RecipeStep with JSON serialization
class RecipeStepModel extends RecipeStep {
  /// Creates a RecipeStepModel
  const RecipeStepModel({
    required super.stepNumber,
    required super.instruction,
    super.imageUrl,
    super.duration,
    super.timerRequired,
    super.deviceAction,
  });

  /// Creates a RecipeStepModel from JSON
  factory RecipeStepModel.fromJson(Map<String, dynamic> json) {
    return RecipeStepModel(
      stepNumber: json['step_number'] as int,
      instruction: json['instruction'] as String,
      imageUrl: json['image_url'] as String?,
      duration: json['duration'] as int?,
      timerRequired: json['timer_required'] as bool? ?? false,
      deviceAction: json['device_action'] != null
          ? DeviceActionModel.fromJson(
              json['device_action'] as Map<String, dynamic>,
            )
          : null,
    );
  }

  /// Creates a RecipeStepModel from entity
  factory RecipeStepModel.fromEntity(RecipeStep entity) {
    return RecipeStepModel(
      stepNumber: entity.stepNumber,
      instruction: entity.instruction,
      imageUrl: entity.imageUrl,
      duration: entity.duration,
      timerRequired: entity.timerRequired,
      deviceAction: entity.deviceAction != null
          ? DeviceActionModel.fromEntity(entity.deviceAction!)
          : null,
    );
  }

  /// Converts to JSON
  Map<String, dynamic> toJson() {
    return {
      'step_number': stepNumber,
      'instruction': instruction,
      'image_url': imageUrl,
      'duration': duration,
      'timer_required': timerRequired,
      'device_action': deviceAction != null
          ? DeviceActionModel.fromEntity(deviceAction!).toJson()
          : null,
    };
  }
}

/// Data model for DeviceAction with JSON serialization
class DeviceActionModel extends DeviceAction {
  /// Creates a DeviceActionModel
  const DeviceActionModel({
    required super.deviceType,
    required super.action,
    super.temperature,
    super.duration,
    super.parameters,
  });

  /// Creates a DeviceActionModel from JSON
  factory DeviceActionModel.fromJson(Map<String, dynamic> json) {
    return DeviceActionModel(
      deviceType: json['device_type'] as String,
      action: json['action'] as String,
      temperature: json['temperature'] as int?,
      duration: json['duration'] as int?,
      parameters: json['parameters'] != null
          ? Map<String, dynamic>.from(json['parameters'] as Map)
          : null,
    );
  }

  /// Creates a DeviceActionModel from entity
  factory DeviceActionModel.fromEntity(DeviceAction entity) {
    return DeviceActionModel(
      deviceType: entity.deviceType,
      action: entity.action,
      temperature: entity.temperature,
      duration: entity.duration,
      parameters: entity.parameters,
    );
  }

  /// Converts to JSON
  Map<String, dynamic> toJson() {
    return {
      'device_type': deviceType,
      'action': action,
      'temperature': temperature,
      'duration': duration,
      'parameters': parameters,
    };
  }
}

/// Data model for NutritionInfo with JSON serialization
class NutritionInfoModel extends NutritionInfo {
  /// Creates a NutritionInfoModel
  const NutritionInfoModel({
    required super.calories,
    super.protein,
    super.carbohydrates,
    super.fat,
    super.fiber,
    super.sugar,
    super.sodium,
    super.servingSize,
  });

  /// Creates a NutritionInfoModel from JSON
  factory NutritionInfoModel.fromJson(Map<String, dynamic> json) {
    return NutritionInfoModel(
      calories: json['calories'] as int,
      protein: (json['protein'] as num?)?.toDouble(),
      carbohydrates: (json['carbohydrates'] as num?)?.toDouble(),
      fat: (json['fat'] as num?)?.toDouble(),
      fiber: (json['fiber'] as num?)?.toDouble(),
      sugar: (json['sugar'] as num?)?.toDouble(),
      sodium: json['sodium'] as int?,
      servingSize: json['serving_size'] as String?,
    );
  }

  /// Creates a NutritionInfoModel from entity
  factory NutritionInfoModel.fromEntity(NutritionInfo entity) {
    return NutritionInfoModel(
      calories: entity.calories,
      protein: entity.protein,
      carbohydrates: entity.carbohydrates,
      fat: entity.fat,
      fiber: entity.fiber,
      sugar: entity.sugar,
      sodium: entity.sodium,
      servingSize: entity.servingSize,
    );
  }

  /// Converts to JSON
  Map<String, dynamic> toJson() {
    return {
      'calories': calories,
      'protein': protein,
      'carbohydrates': carbohydrates,
      'fat': fat,
      'fiber': fiber,
      'sugar': sugar,
      'sodium': sodium,
      'serving_size': servingSize,
    };
  }
}
