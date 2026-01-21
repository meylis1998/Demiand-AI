import 'package:demiand_ai/features/recipes/domain/entities/recipe.dart';
import 'package:equatable/equatable.dart';

/// Status for recipe detail operations
enum RecipeDetailStatus {
  /// Initial state
  initial,

  /// Loading recipe
  loading,

  /// Recipe loaded successfully
  loaded,

  /// Error occurred
  error,

  /// Caching recipe
  caching,

  /// Rating recipe
  rating,
}

/// State for recipe detail
class RecipeDetailState extends Equatable {
  /// Creates a RecipeDetailState
  const RecipeDetailState({
    this.status = RecipeDetailStatus.initial,
    this.recipe,
    this.errorMessage,
    this.isCached = false,
    this.currentStepIndex = 0,
  });

  /// Initial state
  const RecipeDetailState.initial() : this();

  /// Current status
  final RecipeDetailStatus status;

  /// The recipe
  final Recipe? recipe;

  /// Error message if any
  final String? errorMessage;

  /// Whether recipe is cached for offline
  final bool isCached;

  /// Current step index when in cooking mode
  final int currentStepIndex;

  /// Whether currently loading
  bool get isLoading => status == RecipeDetailStatus.loading;

  /// Whether loaded successfully
  bool get isLoaded => status == RecipeDetailStatus.loaded && recipe != null;

  /// Current step when in cooking mode
  RecipeStep? get currentStep {
    if (recipe == null || recipe!.steps.isEmpty) return null;
    if (currentStepIndex >= recipe!.steps.length) return null;
    return recipe!.steps[currentStepIndex];
  }

  /// Whether there is a next step
  bool get hasNextStep {
    if (recipe == null) return false;
    return currentStepIndex < recipe!.steps.length - 1;
  }

  /// Whether there is a previous step
  bool get hasPreviousStep => currentStepIndex > 0;

  /// Progress through cooking steps (0.0 to 1.0)
  double get cookingProgress {
    if (recipe == null || recipe!.steps.isEmpty) return 0.0;
    return (currentStepIndex + 1) / recipe!.steps.length;
  }

  /// Creates a copy with updated fields
  RecipeDetailState copyWith({
    RecipeDetailStatus? status,
    Recipe? recipe,
    String? errorMessage,
    bool? isCached,
    int? currentStepIndex,
    bool clearError = false,
  }) {
    return RecipeDetailState(
      status: status ?? this.status,
      recipe: recipe ?? this.recipe,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isCached: isCached ?? this.isCached,
      currentStepIndex: currentStepIndex ?? this.currentStepIndex,
    );
  }

  @override
  List<Object?> get props => [
        status,
        recipe,
        errorMessage,
        isCached,
        currentStepIndex,
      ];
}
