# Module 2: AI Assistant

## Overview

The AI Assistant is DEMIAND's intelligent culinary helper that provides personalized cooking guidance, recipe recommendations, calorie calculations, and technical support. Originally deployed as a Telegram bot (@demiand_ai_bot), it's now integrated directly into the mobile application.

---

## 1. Feature Requirements

### 1.1 Core AI Capabilities

| ID | Feature | Description | Priority |
|----|---------|-------------|----------|
| AI-001 | Photo Recipe Search | Find recipes by photographing ingredients | Must Have |
| AI-002 | Ingredient List Search | Get recipes from text ingredient list | Must Have |
| AI-003 | Packaging Recognition | Scan semi-finished product packaging for cooking instructions | Must Have |
| AI-004 | Calorie Calculator | Estimate KBJU from food photo | Must Have |
| AI-005 | Conversational Q&A | Answer cooking and air fryer questions | Must Have |
| AI-006 | Meal Planning | Generate weekly meal plans | Should Have |
| AI-007 | Device Support | Answer questions about DEMIAND products | Should Have |
| AI-008 | Accessory Recommendations | Suggest accessories based on cooking needs | Should Have |
| AI-009 | Recipe Adaptation | Modify recipes for dietary restrictions | Nice to Have |
| AI-010 | Voice Input | Speech-to-text for hands-free cooking | Nice to Have |

### 1.2 Non-Functional Requirements

| ID | Requirement | Metric |
|----|-------------|--------|
| AI-NFR-001 | Response time (text) | < 3 seconds |
| AI-NFR-002 | Response time (image analysis) | < 5 seconds |
| AI-NFR-003 | Streaming response | First token < 500ms |
| AI-NFR-004 | Offline fallback | Cached responses for common queries |
| AI-NFR-005 | Context retention | Last 10 messages in conversation |

---

## 2. AI Service Architecture

### 2.1 High-Level Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                     Flutter Application                      │
├─────────────────────────────────────────────────────────────┤
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────────────┐  │
│  │   AI Chat   │  │   Photo     │  │   Quick Actions     │  │
│  │   Screen    │  │   Picker    │  │   (Buttons)         │  │
│  └──────┬──────┘  └──────┬──────┘  └──────────┬──────────┘  │
│         │                │                     │             │
│  ┌──────┴────────────────┴─────────────────────┴──────────┐  │
│  │                  AI Assistant BLoC                      │  │
│  └──────────────────────────┬──────────────────────────────┘  │
│                             │                                │
│  ┌──────────────────────────┴──────────────────────────────┐  │
│  │                  AI Repository                           │  │
│  │  ┌─────────────┐  ┌─────────────┐  ┌─────────────────┐  │  │
│  │  │   OpenAI    │  │   Vision    │  │   Knowledge     │  │  │
│  │  │   Service   │  │   Service   │  │   Base Service  │  │  │
│  │  └─────────────┘  └─────────────┘  └─────────────────┘  │  │
│  └──────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                      Backend Services                        │
├─────────────────────────────────────────────────────────────┤
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────────────┐  │
│  │   LLM API   │  │   Vision    │  │   DEMIAND           │  │
│  │  (GPT/Claude)│  │   Model     │  │   Knowledge DB      │  │
│  └─────────────┘  └─────────────┘  └─────────────────────┘  │
└─────────────────────────────────────────────────────────────┘
```

### 2.2 System Components

```dart
/// Main AI service interface
abstract class AiAssistantService {
  // Conversational
  Stream<String> chat(String message, ChatContext context);
  Future<String> chatComplete(String message, ChatContext context);

  // Image-based
  Future<List<Recipe>> findRecipesByPhoto(File image);
  Future<NutritionAnalysis> analyzeCalories(File image);
  Future<CookingInstructions> recognizePackaging(File image);
  Future<List<String>> identifyIngredients(File image);

  // Recipe search
  Future<List<Recipe>> findRecipesByIngredients(List<String> ingredients);
  Future<Recipe> adaptRecipe(Recipe recipe, DietaryRestrictions restrictions);

  // Planning
  Future<MealPlan> generateMealPlan(MealPlanRequest request);

  // Support
  Future<String> answerProductQuestion(String question, String? modelId);
  Future<List<Accessory>> recommendAccessories(String modelId, List<String> cookingNeeds);
}

/// Chat context for conversation continuity
class ChatContext {
  final String conversationId;
  final List<ChatMessage> messages;
  final UserPreferences? userPreferences;
  final String? currentDeviceModel;

  const ChatContext({
    required this.conversationId,
    required this.messages,
    this.userPreferences,
    this.currentDeviceModel,
  });

  ChatContext addMessage(ChatMessage message) {
    return ChatContext(
      conversationId: conversationId,
      messages: [...messages, message],
      userPreferences: userPreferences,
      currentDeviceModel: currentDeviceModel,
    );
  }

  /// Keep only last N messages for context window
  ChatContext trimmed(int maxMessages) {
    if (messages.length <= maxMessages) return this;
    return ChatContext(
      conversationId: conversationId,
      messages: messages.sublist(messages.length - maxMessages),
      userPreferences: userPreferences,
      currentDeviceModel: currentDeviceModel,
    );
  }
}
```

---

## 3. Data Models

### 3.1 Chat Models

```dart
/// Chat message with role and content
class ChatMessage {
  final String id;
  final MessageRole role;
  final MessageContent content;
  final DateTime timestamp;
  final MessageStatus status;
  final MessageMetadata? metadata;

  const ChatMessage({
    required this.id,
    required this.role,
    required this.content,
    required this.timestamp,
    this.status = MessageStatus.sent,
    this.metadata,
  });
}

/// Message roles
enum MessageRole {
  user,
  assistant,
  system,
}

/// Message status
enum MessageStatus {
  sending,
  sent,
  delivered,
  error,
}

/// Rich message content (text, images, cards)
sealed class MessageContent {
  const MessageContent();
}

class TextContent extends MessageContent {
  final String text;
  const TextContent(this.text);
}

class ImageContent extends MessageContent {
  final String imageUrl;
  final String? localPath;
  final String? caption;
  const ImageContent({
    required this.imageUrl,
    this.localPath,
    this.caption,
  });
}

class RecipeCardContent extends MessageContent {
  final RecipeSummary recipe;
  const RecipeCardContent(this.recipe);
}

class RecipeListContent extends MessageContent {
  final List<RecipeSummary> recipes;
  final String? title;
  const RecipeListContent(this.recipes, {this.title});
}

class NutritionContent extends MessageContent {
  final NutritionAnalysis analysis;
  const NutritionContent(this.analysis);
}

class MealPlanContent extends MessageContent {
  final MealPlan plan;
  const MealPlanContent(this.plan);
}

class QuickActionsContent extends MessageContent {
  final List<QuickAction> actions;
  const QuickActionsContent(this.actions);
}

class ErrorContent extends MessageContent {
  final String message;
  final bool canRetry;
  const ErrorContent(this.message, {this.canRetry = true});
}

/// Message metadata for analytics and debugging
class MessageMetadata {
  final Duration? processingTime;
  final String? modelUsed;
  final int? tokensUsed;
  final double? confidence;

  const MessageMetadata({
    this.processingTime,
    this.modelUsed,
    this.tokensUsed,
    this.confidence,
  });
}

/// Quick action button
class QuickAction {
  final String id;
  final String label;
  final String icon;
  final QuickActionType type;
  final Map<String, dynamic>? payload;

  const QuickAction({
    required this.id,
    required this.label,
    required this.icon,
    required this.type,
    this.payload,
  });
}

enum QuickActionType {
  findRecipe,
  scanIngredients,
  calculateCalories,
  scanPackaging,
  createMealPlan,
  askQuestion,
  viewRecipe,
}
```

### 3.2 Analysis Models

```dart
/// Result of photo ingredient identification
class IngredientAnalysis {
  final List<IdentifiedIngredient> ingredients;
  final double overallConfidence;
  final String? rawImageUrl;

  const IngredientAnalysis({
    required this.ingredients,
    required this.overallConfidence,
    this.rawImageUrl,
  });
}

class IdentifiedIngredient {
  final String name;
  final String? normalizedName;  // standardized ingredient name
  final double confidence;
  final BoundingBox? boundingBox; // location in image
  final String? quantity;         // estimated quantity

  const IdentifiedIngredient({
    required this.name,
    this.normalizedName,
    required this.confidence,
    this.boundingBox,
    this.quantity,
  });
}

class BoundingBox {
  final double x;
  final double y;
  final double width;
  final double height;

  const BoundingBox({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
  });
}

/// Result of calorie/nutrition analysis
class NutritionAnalysis {
  final String dishName;
  final double confidence;
  final NutritionInfo nutrition;
  final String? portionDescription;
  final List<NutritionComponent> breakdown;
  final List<String> warnings;  // e.g., "Estimation may vary"

  const NutritionAnalysis({
    required this.dishName,
    required this.confidence,
    required this.nutrition,
    this.portionDescription,
    required this.breakdown,
    this.warnings = const [],
  });
}

class NutritionComponent {
  final String name;
  final double percentage;
  final NutritionInfo nutrition;

  const NutritionComponent({
    required this.name,
    required this.percentage,
    required this.nutrition,
  });
}

/// Result of packaging scan
class PackagingAnalysis {
  final String productName;
  final String? brand;
  final String? barcode;
  final double confidence;
  final CookingInstructions instructions;
  final NutritionInfo? nutrition;
  final List<String> ingredients;
  final List<String> allergens;

  const PackagingAnalysis({
    required this.productName,
    this.brand,
    this.barcode,
    required this.confidence,
    required this.instructions,
    this.nutrition,
    this.ingredients = const [],
    this.allergens = const [],
  });
}

/// Cooking instructions extracted from packaging or AI
class CookingInstructions {
  final int temperature;        // Celsius
  final int time;               // minutes
  final CookingProgram? recommendedProgram;
  final HeatingMode? heatingMode;
  final List<String> steps;
  final List<String> tips;
  final bool needsPreheating;
  final bool needsFlipping;     // flip halfway
  final int? flipAtMinute;

  const CookingInstructions({
    required this.temperature,
    required this.time,
    this.recommendedProgram,
    this.heatingMode,
    this.steps = const [],
    this.tips = const [],
    this.needsPreheating = true,
    this.needsFlipping = false,
    this.flipAtMinute,
  });
}
```

### 3.3 Meal Planning Models

```dart
/// Meal plan request parameters
class MealPlanRequest {
  final int daysCount;
  final int mealsPerDay;
  final int targetCaloriesPerDay;
  final DietaryRestrictions? restrictions;
  final List<String> preferredCategories;
  final List<String> excludeIngredients;
  final CookingComplexityPreference complexity;
  final bool balanceNutrients;
  final List<String>? availableIngredients;

  const MealPlanRequest({
    this.daysCount = 7,
    this.mealsPerDay = 3,
    this.targetCaloriesPerDay = 2000,
    this.restrictions,
    this.preferredCategories = const [],
    this.excludeIngredients = const [],
    this.complexity = CookingComplexityPreference.mixed,
    this.balanceNutrients = true,
    this.availableIngredients,
  });
}

enum CookingComplexityPreference {
  quick,    // mostly easy, fast recipes
  mixed,    // variety of difficulties
  gourmet,  // more complex recipes
}

/// Dietary restrictions
class DietaryRestrictions {
  final bool vegetarian;
  final bool vegan;
  final bool glutenFree;
  final bool dairyFree;
  final bool lowCarb;
  final bool lowFat;
  final bool highProtein;
  final List<String> allergies;
  final List<String> customExclusions;

  const DietaryRestrictions({
    this.vegetarian = false,
    this.vegan = false,
    this.glutenFree = false,
    this.dairyFree = false,
    this.lowCarb = false,
    this.lowFat = false,
    this.highProtein = false,
    this.allergies = const [],
    this.customExclusions = const [],
  });
}

/// Generated meal plan
class MealPlan {
  final String id;
  final List<MealPlanDay> days;
  final NutritionSummary nutritionSummary;
  final ShoppingList shoppingList;
  final DateTime generatedAt;

  const MealPlan({
    required this.id,
    required this.days,
    required this.nutritionSummary,
    required this.shoppingList,
    required this.generatedAt,
  });

  int get totalRecipes => days.fold(0, (sum, day) => sum + day.meals.length);
}

class MealPlanDay {
  final int dayNumber;
  final DateTime? date;
  final List<PlannedMeal> meals;
  final NutritionInfo dailyTotal;

  const MealPlanDay({
    required this.dayNumber,
    this.date,
    required this.meals,
    required this.dailyTotal,
  });
}

class PlannedMeal {
  final MealType type;
  final Recipe recipe;
  final int servings;
  final NutritionInfo nutrition;
  final String? notes;

  const PlannedMeal({
    required this.type,
    required this.recipe,
    this.servings = 1,
    required this.nutrition,
    this.notes,
  });
}

enum MealType {
  breakfast('Завтрак'),
  lunch('Обед'),
  dinner('Ужин'),
  snack('Перекус');

  final String displayName;
  const MealType(this.displayName);
}

/// Shopping list from meal plan
class ShoppingList {
  final List<ShoppingCategory> categories;
  final int totalItems;

  const ShoppingList({
    required this.categories,
    required this.totalItems,
  });
}

class ShoppingCategory {
  final String name;
  final List<ShoppingItem> items;

  const ShoppingCategory({
    required this.name,
    required this.items,
  });
}

class ShoppingItem {
  final String name;
  final double quantity;
  final IngredientUnit unit;
  final List<String> usedInRecipes;
  final bool isOptional;

  const ShoppingItem({
    required this.name,
    required this.quantity,
    required this.unit,
    required this.usedInRecipes,
    this.isOptional = false,
  });
}

class NutritionSummary {
  final double avgCaloriesPerDay;
  final double avgProteinsPerDay;
  final double avgFatsPerDay;
  final double avgCarbsPerDay;
  final Map<String, int> categoryDistribution;

  const NutritionSummary({
    required this.avgCaloriesPerDay,
    required this.avgProteinsPerDay,
    required this.avgFatsPerDay,
    required this.avgCarbsPerDay,
    required this.categoryDistribution,
  });
}
```

---

## 4. API Contracts

### 4.1 Chat Endpoints

```yaml
# AI Chat API Endpoints

# Send message and get streaming response
POST /api/v1/ai/chat
  Headers:
    - Authorization: Bearer {token}
    - Accept: text/event-stream  # for SSE streaming
  Body:
    conversation_id: string (optional, creates new if omitted)
    message: string
    context:
      device_model: string? (user's air fryer model)
      recent_recipes: string[]? (recently viewed recipe IDs)
  Response: Server-Sent Events stream
    event: message_start
    data: { message_id: string }

    event: content_delta
    data: { delta: string }

    event: content_complete
    data: { full_content: string, metadata: MessageMetadata }

    event: recipe_suggestion
    data: { recipes: RecipeSummary[] }

    event: error
    data: { error: string, code: string }

# Get conversation history
GET /api/v1/ai/conversations/{conversation_id}
  Query Parameters:
    - limit: int (default: 50)
    - before: string (message_id for pagination)
  Response: { messages: ChatMessage[], has_more: bool }

# List user's conversations
GET /api/v1/ai/conversations
  Query Parameters:
    - limit: int (default: 20)
    - page: int
  Response: PaginatedResponse<ConversationSummary>

# Delete conversation
DELETE /api/v1/ai/conversations/{conversation_id}
  Response: { success: bool }
```

### 4.2 Image Analysis Endpoints

```yaml
# Photo-based AI Features

# Identify ingredients from photo
POST /api/v1/ai/analyze/ingredients
  Headers:
    - Content-Type: multipart/form-data
  Body:
    - image: File (JPEG/PNG, max 10MB)
  Response:
    ingredients: IdentifiedIngredient[]
    overall_confidence: float
    suggested_recipes: RecipeSummary[] (top 5 matches)

# Calculate calories from food photo
POST /api/v1/ai/analyze/calories
  Headers:
    - Content-Type: multipart/form-data
  Body:
    - image: File
    - portion_hint: string? (e.g., "half plate", "one serving")
  Response:
    dish_name: string
    confidence: float
    nutrition: NutritionInfo
    portion_description: string
    breakdown: NutritionComponent[]
    warnings: string[]

# Scan product packaging
POST /api/v1/ai/analyze/packaging
  Headers:
    - Content-Type: multipart/form-data
  Body:
    - image: File
    - device_model: string? (for optimized instructions)
  Response:
    product_name: string
    brand: string?
    confidence: float
    cooking_instructions: CookingInstructions
    nutrition: NutritionInfo?
    ingredients: string[]
    allergens: string[]

# Find recipes by ingredients
POST /api/v1/ai/recipes/by-ingredients
  Body:
    ingredients: string[]
    must_use_all: bool (default: false)
    max_additional_ingredients: int (default: 5)
    dietary_restrictions: DietaryRestrictions?
    limit: int (default: 10)
  Response:
    recipes: RecipeMatch[]

RecipeMatch:
  recipe: RecipeSummary
  matching_ingredients: string[]
  missing_ingredients: string[]
  match_score: float
```

### 4.3 Meal Planning Endpoints

```yaml
# Meal Planning API

# Generate meal plan
POST /api/v1/ai/meal-plan
  Body: MealPlanRequest
  Response:
    plan: MealPlan
    alternatives: Recipe[] (swap suggestions)

# Regenerate single meal
POST /api/v1/ai/meal-plan/{plan_id}/regenerate-meal
  Body:
    day: int
    meal_type: string
    reason: string? (e.g., "don't like fish")
  Response:
    updated_meal: PlannedMeal
    updated_nutrition: NutritionInfo

# Get shopping list
GET /api/v1/ai/meal-plan/{plan_id}/shopping-list
  Query Parameters:
    - servings_multiplier: float (default: 1.0)
    - exclude_pantry: bool (default: false)
  Response: ShoppingList

# Save meal plan
POST /api/v1/ai/meal-plan/{plan_id}/save
  Response: { success: bool, saved_plan_id: string }

# Get user's saved meal plans
GET /api/v1/users/me/meal-plans
  Query Parameters:
    - page: int
    - limit: int
  Response: PaginatedResponse<MealPlanSummary>
```

### 4.4 Support Endpoints

```yaml
# Product Support AI

# Ask about DEMIAND products
POST /api/v1/ai/support/ask
  Body:
    question: string
    device_model: string? (for context)
    category: string? (device|accessory|cooking|troubleshooting)
  Response:
    answer: string
    related_products: Product[]?
    related_articles: SupportArticle[]?
    confidence: float

# Get accessory recommendations
POST /api/v1/ai/support/accessories
  Body:
    device_model: string
    cooking_needs: string[] (e.g., ["kebab", "baking", "dehydrating"])
    budget: string? (low|medium|high)
  Response:
    recommendations: AccessoryRecommendation[]

AccessoryRecommendation:
  accessory: Accessory
  reason: string
  priority: int
  compatible: bool
```

---

## 5. State Management (Cubit)

Using Cubit for the AI module for simpler state transitions with direct method calls.

### 5.1 State Definitions

```dart
/// Conversation state
@freezed
class ConversationState with _$ConversationState {
  const factory ConversationState.initial() = ConversationInitial;
  const factory ConversationState.loading() = ConversationLoading;
  const factory ConversationState.loaded(Conversation conversation) = ConversationLoaded;
  const factory ConversationState.error(String message) = ConversationError;
}

/// Meal plan state
@freezed
class MealPlanState with _$MealPlanState {
  const factory MealPlanState.initial() = MealPlanInitial;
  const factory MealPlanState.loading() = MealPlanLoading;
  const factory MealPlanState.loaded(MealPlan plan) = MealPlanLoaded;
  const factory MealPlanState.error(String message) = MealPlanError;
}

/// AI typing state
@freezed
class AiTypingState with _$AiTypingState {
  const factory AiTypingState({
    @Default(false) bool isTyping,
    ChatMessage? pendingMessage,
  }) = _AiTypingState;
}
```

### 5.2 Conversation Cubit

```dart
/// Manages conversation state and message sending
class ConversationCubit extends Cubit<ConversationState> {
  final AiAssistantService _service;
  StreamSubscription<String>? _responseSubscription;

  ConversationCubit(this._service) : super(const ConversationState.initial());

  /// Start a new conversation
  Future<void> startNew() async {
    emit(const ConversationState.loading());
    try {
      final conversation = await _service.createConversation();
      emit(ConversationState.loaded(conversation));
    } catch (e) {
      emit(ConversationState.error(e.toString()));
    }
  }

  /// Load existing conversation
  Future<void> load(String conversationId) async {
    emit(const ConversationState.loading());
    try {
      final conversation = await _service.getConversation(conversationId);
      emit(ConversationState.loaded(conversation));
    } catch (e) {
      emit(ConversationState.error(e.toString()));
    }
  }

  /// Send a text message
  Future<void> sendMessage(String text) async {
    final currentState = state;
    if (currentState is! ConversationLoaded) return;

    final conversation = currentState.conversation;

    // Create user message
    final userMessage = ChatMessage(
      id: const Uuid().v4(),
      role: MessageRole.user,
      content: TextContent(text),
      timestamp: DateTime.now(),
      status: MessageStatus.sending,
    );

    // Optimistic update
    _addMessage(conversation, userMessage);

    // Create placeholder for AI response
    final aiMessageId = const Uuid().v4();
    final aiMessage = ChatMessage(
      id: aiMessageId,
      role: MessageRole.assistant,
      content: const TextContent(''),
      timestamp: DateTime.now(),
      status: MessageStatus.sending,
    );

    final stateAfterUser = state;
    if (stateAfterUser is ConversationLoaded) {
      _addMessage(stateAfterUser.conversation, aiMessage);
    }

    // Stream response
    final buffer = StringBuffer();

    await _responseSubscription?.cancel();
    _responseSubscription = _service
        .chat(text, conversation.context)
        .listen(
          (chunk) {
            buffer.write(chunk);
            _updateMessageContent(aiMessageId, buffer.toString());
          },
          onDone: () {
            _updateMessageStatus(aiMessageId, MessageStatus.sent);
            _updateMessageStatus(userMessage.id, MessageStatus.sent);
          },
          onError: (e) {
            _updateMessageContent(
              aiMessageId,
              'Произошла ошибка. Попробуйте еще раз.',
            );
            _updateMessageStatus(aiMessageId, MessageStatus.error);
          },
        );
  }

  /// Send message with image
  Future<void> sendImageMessage(File image, {String? caption}) async {
    final currentState = state;
    if (currentState is! ConversationLoaded) return;

    final conversation = currentState.conversation;

    final userMessage = ChatMessage(
      id: const Uuid().v4(),
      role: MessageRole.user,
      content: ImageContent(
        imageUrl: image.path,
        localPath: image.path,
        caption: caption,
      ),
      timestamp: DateTime.now(),
      status: MessageStatus.sending,
    );

    _addMessage(conversation, userMessage);

    // Analyze image and respond
    try {
      final analysis = await _service.identifyIngredients(image);
      final recipes = await _service.findRecipesByIngredients(
        analysis.ingredients.map((i) => i.name).toList(),
      );

      final aiMessage = ChatMessage(
        id: const Uuid().v4(),
        role: MessageRole.assistant,
        content: RecipeListContent(
          recipes,
          title: 'Вот что можно приготовить из ваших продуктов:',
        ),
        timestamp: DateTime.now(),
        status: MessageStatus.sent,
      );

      _updateMessageStatus(userMessage.id, MessageStatus.sent);
      final latestState = state;
      if (latestState is ConversationLoaded) {
        _addMessage(latestState.conversation, aiMessage);
      }
    } catch (e) {
      final errorMessage = ChatMessage(
        id: const Uuid().v4(),
        role: MessageRole.assistant,
        content: ErrorContent(
          'Не удалось распознать продукты. Попробуйте сделать фото при лучшем освещении.',
        ),
        timestamp: DateTime.now(),
        status: MessageStatus.sent,
      );
      final latestState = state;
      if (latestState is ConversationLoaded) {
        _addMessage(latestState.conversation, errorMessage);
      }
    }
  }

  void _addMessage(Conversation conversation, ChatMessage message) {
    emit(ConversationState.loaded(
      conversation.copyWith(
        messages: [...conversation.messages, message],
      ),
    ));
  }

  void _updateMessageContent(String messageId, String content) {
    final currentState = state;
    if (currentState is! ConversationLoaded) return;

    emit(ConversationState.loaded(
      currentState.conversation.copyWith(
        messages: currentState.conversation.messages.map((m) {
          if (m.id == messageId) {
            return m.copyWith(content: TextContent(content));
          }
          return m;
        }).toList(),
      ),
    ));
  }

  void _updateMessageStatus(String messageId, MessageStatus status) {
    final currentState = state;
    if (currentState is! ConversationLoaded) return;

    emit(ConversationState.loaded(
      currentState.conversation.copyWith(
        messages: currentState.conversation.messages.map((m) {
          if (m.id == messageId) {
            return m.copyWith(status: status);
          }
          return m;
        }).toList(),
      ),
    ));
  }

  @override
  Future<void> close() {
    _responseSubscription?.cancel();
    return super.close();
  }
}
```

### 5.3 Meal Plan Cubit

```dart
/// Manages meal plan generation and modifications
class MealPlanCubit extends Cubit<MealPlanState> {
  final AiAssistantService _service;

  MealPlanCubit(this._service) : super(const MealPlanState.initial());

  /// Generate a new meal plan
  Future<void> generate(MealPlanRequest request) async {
    emit(const MealPlanState.loading());
    try {
      final plan = await _service.generateMealPlan(request);
      emit(MealPlanState.loaded(plan));
    } catch (e) {
      emit(MealPlanState.error(e.toString()));
    }
  }

  /// Swap a meal with alternative
  Future<void> swapMeal(int dayIndex, MealType mealType, String reason) async {
    final currentState = state;
    if (currentState is! MealPlanLoaded) return;

    final currentPlan = currentState.plan;

    try {
      final newMeal = await _service.regenerateMeal(
        planId: currentPlan.id,
        day: dayIndex,
        mealType: mealType,
        reason: reason,
      );

      emit(MealPlanState.loaded(
        currentPlan.copyWith(
          days: currentPlan.days.map((day) {
            if (day.dayNumber == dayIndex) {
              return day.copyWith(
                meals: day.meals.map((meal) {
                  if (meal.type == mealType) return newMeal;
                  return meal;
                }).toList(),
              );
            }
            return day;
          }).toList(),
        ),
      ));
    } catch (e) {
      // Show error but keep current plan
      // Error handling in UI
    }
  }

  /// Save current plan
  Future<String?> save() async {
    final currentState = state;
    if (currentState is! MealPlanLoaded) return null;

    try {
      return await _service.saveMealPlan(currentState.plan.id);
    } catch (e) {
      return null;
    }
  }

  /// Clear current plan
  void clear() {
    emit(const MealPlanState.initial());
  }
}
```

---

## 6. UI Components

### 6.1 Screen Structure

```
ai_assistant/
├── pages/
│   ├── ai_chat_page.dart            # Main chat interface
│   ├── ingredient_scan_page.dart    # Camera for ingredient photo
│   ├── calorie_scan_page.dart       # Camera for food photo
│   ├── packaging_scan_page.dart     # Camera for packaging
│   ├── meal_plan_page.dart          # Meal planning wizard
│   ├── meal_plan_result_page.dart   # Generated plan view
│   └── shopping_list_page.dart      # Shopping list from plan
├── widgets/
│   ├── chat/
│   │   ├── message_bubble.dart      # Single message
│   │   ├── text_message.dart        # Text content
│   │   ├── image_message.dart       # Image content
│   │   ├── recipe_card_message.dart # Recipe suggestion
│   │   ├── recipe_list_message.dart # Multiple recipes
│   │   ├── nutrition_message.dart   # Calorie analysis result
│   │   ├── typing_indicator.dart    # AI is typing...
│   │   ├── quick_actions.dart       # Action buttons
│   │   └── chat_input.dart          # Input with attachments
│   ├── scan/
│   │   ├── camera_overlay.dart      # Camera UI
│   │   ├── ingredient_tags.dart     # Identified ingredients
│   │   └── scan_result_card.dart    # Analysis result
│   ├── meal_plan/
│   │   ├── day_card.dart            # Single day meals
│   │   ├── meal_card.dart           # Single meal
│   │   ├── nutrition_summary.dart   # Plan nutrition
│   │   └── plan_preferences.dart    # Configuration form
│   └── common/
│       ├── ai_avatar.dart           # Assistant avatar
│       └── confidence_indicator.dart # Accuracy display
└── blocs/
    ├── conversation_cubit.dart
    ├── meal_plan_cubit.dart
    └── analysis_cubit.dart
```

### 6.2 Key Widget Specifications

#### Chat Input Widget
```dart
/// Chat input with text, image, and voice support
class AiChatInput extends StatelessWidget {
  // Structure:
  // ┌─────────────────────────────────────────┐
  // │ [📷] [🎤]  Type your message...   [➤]  │
  // └─────────────────────────────────────────┘
  //
  // Expanded (with quick actions):
  // ┌─────────────────────────────────────────┐
  // │  📸 Найти рецепт   🍽️ Калории          │
  // │  📦 Сканировать    📋 План питания     │
  // ├─────────────────────────────────────────┤
  // │ [📷] [🎤]  Type your message...   [➤]  │
  // └─────────────────────────────────────────┘

  final TextEditingController controller;
  final VoidCallback onSend;
  final VoidCallback onCameraTap;
  final VoidCallback onVoiceTap;
  final Function(QuickActionType) onQuickAction;
  final bool showQuickActions;
}
```

#### Message Bubble Widget
```dart
/// Adaptive message bubble for different content types
class MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final VoidCallback? onRecipeTap;
  final VoidCallback? onRetry;

  // User message (right-aligned):
  // ┌─────────────────────────┐
  // │  What can I cook with   │
  // │  chicken and potatoes?  │
  // └─────────────────────────┘
  //                    12:45 ✓

  // Assistant message (left-aligned):
  // 🤖 ┌─────────────────────────┐
  //    │  I found 5 recipes for  │
  //    │  you! Here are the best │
  //    │  options:               │
  //    │                         │
  //    │  [Recipe Card 1]        │
  //    │  [Recipe Card 2]        │
  //    │  [Recipe Card 3]        │
  //    └─────────────────────────┘

  @override
  Widget build(BuildContext context) {
    return switch (message.content) {
      TextContent content => _buildTextBubble(content),
      ImageContent content => _buildImageBubble(content),
      RecipeCardContent content => _buildRecipeCard(content),
      RecipeListContent content => _buildRecipeList(content),
      NutritionContent content => _buildNutritionCard(content),
      MealPlanContent content => _buildMealPlanPreview(content),
      QuickActionsContent content => _buildQuickActions(content),
      ErrorContent content => _buildErrorBubble(content),
    };
  }
}
```

#### Ingredient Scan Result Widget
```dart
/// Display identified ingredients with confidence
class IngredientScanResult extends StatelessWidget {
  final IngredientAnalysis analysis;
  final VoidCallback onFindRecipes;
  final VoidCallback onRetake;

  // Structure:
  // ┌─────────────────────────────────────────┐
  // │  [Photo with bounding boxes]            │
  // ├─────────────────────────────────────────┤
  // │  Найденные продукты:                    │
  // │                                         │
  // │  🥔 Картофель        ████████░░ 95%    │
  // │  🍗 Курица           ███████░░░ 88%    │
  // │  🧄 Чеснок           ██████░░░░ 76%    │
  // │  🧅 Лук              █████░░░░░ 65%    │
  // │                                         │
  // │  [Найти рецепты]  [Переснять]          │
  // └─────────────────────────────────────────┘
}
```

#### Meal Plan Day Card
```dart
/// Single day in meal plan
class MealPlanDayCard extends StatelessWidget {
  final MealPlanDay day;
  final Function(MealType) onSwapMeal;
  final Function(PlannedMeal) onMealTap;

  // Structure:
  // ┌─────────────────────────────────────────┐
  // │  День 1 - Понедельник                   │
  // │  1850 ккал                              │
  // ├─────────────────────────────────────────┤
  // │  🌅 Завтрак                             │
  // │  ┌─────────────────────────────┐        │
  // │  │ [img] Омлет с овощами      │ [↻]   │
  // │  │       320 ккал · 15 мин    │        │
  // │  └─────────────────────────────┘        │
  // │                                         │
  // │  🌞 Обед                                │
  // │  ┌─────────────────────────────┐        │
  // │  │ [img] Курица с картошкой   │ [↻]   │
  // │  │       520 ккал · 25 мин    │        │
  // │  └─────────────────────────────┘        │
  // │                                         │
  // │  🌙 Ужин                                │
  // │  ┌─────────────────────────────┐        │
  // │  │ [img] Рыба на пару         │ [↻]   │
  // │  │       380 ккал · 20 мин    │        │
  // │  └─────────────────────────────┘        │
  // └─────────────────────────────────────────┘
}
```

---

## 7. Prompt Engineering

### 7.1 System Prompts

```dart
/// System prompts for different AI functions
abstract class AiPrompts {
  /// Main cooking assistant prompt
  static const String cookingAssistant = '''
Ты — DEMIAND AI, дружелюбный кулинарный помощник для владельцев аэрогрилей DEMIAND.

Твои основные задачи:
1. Помогать находить рецепты для аэрогриля
2. Отвечать на вопросы о приготовлении блюд
3. Давать советы по использованию аэрогриля
4. Адаптировать обычные рецепты для аэрогриля

Правила:
- Всегда отвечай на русском языке
- Будь дружелюбным и позитивным
- Давай конкретные температуры и время приготовления
- Учитывай, что пользователь готовит в аэрогриле DEMIAND
- Если не уверен в ответе, честно скажи об этом
- Не давай медицинских советов

Температурные диапазоны аэрогрилей DEMIAND:
- Дегидрация: 30-70°C
- Йогурт: 35-45°C
- Разморозка: 40-60°C
- Выпечка: 140-180°C
- Основное приготовление: 160-200°C
- Максимум: до 230°C (зависит от модели)

Стандартные программы: курица, крылья, рыба, мясо, картофель фри, пицца, выпечка, овощи, сушка, разморозка, подогрев.
''';

  /// Ingredient recognition prompt
  static const String ingredientRecognition = '''
Проанализируй изображение и определи все видимые продукты питания.

Для каждого продукта укажи:
1. Название на русском языке
2. Уверенность в распознавании (0-100%)
3. Примерное количество, если можно определить

Формат ответа (JSON):
{
  "ingredients": [
    {"name": "название", "confidence": 95, "quantity": "примерно 500г"}
  ]
}

Распознавай только съедобные продукты. Игнорируй упаковку, посуду и другие предметы.
''';

  /// Calorie estimation prompt
  static const String calorieEstimation = '''
Проанализируй изображение готового блюда и оцени его пищевую ценность.

Определи:
1. Название блюда
2. Примерный размер порции
3. Калорийность (ккал)
4. Белки, жиры, углеводы (г)

Учитывай:
- Размер тарелки для оценки порции
- Видимые ингредиенты
- Способ приготовления (жареное, запеченное и т.д.)

Формат ответа (JSON):
{
  "dish_name": "название",
  "portion": "описание порции",
  "confidence": 85,
  "nutrition": {
    "calories": 450,
    "proteins": 25,
    "fats": 15,
    "carbs": 45
  },
  "warnings": ["Точность оценки зависит от скрытых ингредиентов"]
}

Будь консервативен в оценках и всегда указывай предупреждения о возможной погрешности.
''';

  /// Meal planning prompt
  static String mealPlanGeneration(MealPlanRequest request) => '''
Создай план питания на ${request.daysCount} дней с ${request.mealsPerDay} приемами пищи в день.

Требования:
- Целевая калорийность: ${request.targetCaloriesPerDay} ккал/день
- Сложность рецептов: ${request.complexity.name}
${request.restrictions != null ? '- Ограничения: ${_formatRestrictions(request.restrictions!)}' : ''}
${request.excludeIngredients.isNotEmpty ? '- Исключить: ${request.excludeIngredients.join(", ")}' : ''}
${request.preferredCategories.isNotEmpty ? '- Предпочтения: ${request.preferredCategories.join(", ")}' : ''}

Правила:
1. Все рецепты должны быть адаптированы для аэрогриля
2. Балансируй БЖУ в течение дня
3. Не повторяй одинаковые блюда
4. Учитывай сезонность продуктов
5. Завтрак — легче, ужин — питательнее

Формат ответа (JSON): стандартный MealPlan
''';
}
```

---

## 8. Error Handling

### 8.1 AI-Specific Errors

```dart
/// AI service exceptions
sealed class AiException implements Exception {
  String get message;
  String get userMessage;
  bool get canRetry;
}

class AiRateLimitException extends AiException {
  @override
  String get message => 'AI rate limit exceeded';
  @override
  String get userMessage => 'Слишком много запросов. Подождите минуту.';
  @override
  bool get canRetry => true;
}

class AiContextTooLongException extends AiException {
  @override
  String get message => 'Context window exceeded';
  @override
  String get userMessage => 'Начните новый разговор для продолжения.';
  @override
  bool get canRetry => false;
}

class ImageAnalysisException extends AiException {
  final String reason;
  ImageAnalysisException(this.reason);

  @override
  String get message => 'Image analysis failed: $reason';
  @override
  String get userMessage => 'Не удалось распознать изображение. Попробуйте при лучшем освещении.';
  @override
  bool get canRetry => true;
}

class NoIngredientsFoundException extends AiException {
  @override
  String get message => 'No ingredients detected in image';
  @override
  String get userMessage => 'Продукты не найдены на фото. Убедитесь, что продукты хорошо видны.';
  @override
  bool get canRetry => true;
}

class MealPlanGenerationException extends AiException {
  final String reason;
  MealPlanGenerationException(this.reason);

  @override
  String get message => 'Meal plan generation failed: $reason';
  @override
  String get userMessage => 'Не удалось создать план питания. Попробуйте изменить параметры.';
  @override
  bool get canRetry => true;
}
```

### 8.2 Fallback Strategies

| Scenario | Primary Action | Fallback |
|----------|----------------|----------|
| Image recognition fails | Show error, offer retry | Suggest manual ingredient entry |
| Chat response timeout | Retry with shorter context | Show offline suggestions |
| Meal plan fails | Retry with simpler constraints | Offer template plans |
| Low confidence result | Show with warning | Ask for clarification |

---

## 9. Privacy & Data Handling

### 9.1 Data Retention

| Data Type | Retention | Encryption |
|-----------|-----------|------------|
| Chat history | 90 days | At rest |
| Uploaded images | 24 hours (processing only) | In transit |
| Meal plans | Until deleted by user | At rest |
| Usage analytics | Anonymized, 1 year | N/A |

### 9.2 Privacy Controls

```dart
/// User privacy settings for AI features
class AiPrivacySettings {
  final bool saveConversationHistory;
  final bool allowImageAnalysis;
  final bool shareDataForImprovement;
  final bool personalizationEnabled;

  const AiPrivacySettings({
    this.saveConversationHistory = true,
    this.allowImageAnalysis = true,
    this.shareDataForImprovement = false,
    this.personalizationEnabled = true,
  });
}
```

---

## 10. Analytics Events

```dart
/// AI feature analytics
abstract class AiAnalytics {
  // Chat events
  static void chatMessageSent(String conversationId, int messageLength);
  static void chatResponseReceived(String conversationId, Duration latency);
  static void quickActionUsed(QuickActionType type);

  // Image analysis events
  static void ingredientScanStarted();
  static void ingredientScanCompleted(int ingredientsFound, double avgConfidence);
  static void ingredientScanFailed(String errorType);

  static void calorieScanStarted();
  static void calorieScanCompleted(String dishName, double confidence);

  static void packagingScanStarted();
  static void packagingScanCompleted(bool instructionsFound);

  // Meal planning events
  static void mealPlanStarted(MealPlanRequest request);
  static void mealPlanGenerated(int days, int totalRecipes);
  static void mealSwapped(int day, MealType mealType, String reason);
  static void mealPlanSaved(String planId);
  static void shoppingListViewed(String planId);
}
```

---

## 11. Testing Strategy

### 11.1 Unit Tests

```dart
void main() {
  group('ConversationNotifier', () {
    late ConversationNotifier notifier;
    late MockAiAssistantService mockService;

    setUp(() {
      mockService = MockAiAssistantService();
      notifier = ConversationNotifier(mockService);
    });

    test('sendMessage adds user message optimistically', () async {
      when(() => mockService.chat(any(), any()))
          .thenAnswer((_) => Stream.value('Response'));

      await notifier.startNew();
      await notifier.sendMessage('Hello');

      expect(
        notifier.state.value?.messages.first.content,
        isA<TextContent>().having((c) => c.text, 'text', 'Hello'),
      );
    });

    test('streaming response updates message incrementally', () async {
      when(() => mockService.chat(any(), any()))
          .thenAnswer((_) => Stream.fromIterable(['Hello', ' World']));

      await notifier.startNew();
      await notifier.sendMessage('Test');

      // Wait for stream to complete
      await Future.delayed(Duration.zero);

      final aiMessage = notifier.state.value?.messages.last;
      expect(
        (aiMessage?.content as TextContent).text,
        'Hello World',
      );
    });
  });

  group('IngredientAnalysis', () {
    test('identifies common ingredients correctly', () async {
      final service = AiAssistantServiceImpl(...);
      final testImage = File('test_assets/chicken_potatoes.jpg');

      final result = await service.identifyIngredients(testImage);

      expect(result.ingredients, isNotEmpty);
      expect(
        result.ingredients.map((i) => i.name.toLowerCase()),
        containsAll(['курица', 'картофель']),
      );
    });
  });
}
```

### 11.2 Integration Tests

```dart
void main() {
  testWidgets('AI chat flow - send message and receive response', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: BlocProvider<ConversationCubit>(
            create: (_) => ConversationCubit(MockAiAssistantService()),
            child: AiChatPage(),
          ),
        ),
      ),
    );

    // Type message
    await tester.enterText(find.byType(TextField), 'Что приготовить на ужин?');
    await tester.tap(find.byIcon(Icons.send));
    await tester.pump();

    // Verify user message appears
    expect(find.text('Что приготовить на ужин?'), findsOneWidget);

    // Wait for AI response
    await tester.pumpAndSettle();

    // Verify AI responded
    expect(find.byType(MessageBubble), findsNWidgets(2));
  });
}
```

---

## 12. Localization

```dart
abstract class AiStrings {
  // Chat
  static const String aiAssistant = 'AI Ассистент';
  static const String typeMessage = 'Напишите сообщение...';
  static const String aiTyping = 'Печатает...';
  static const String sendMessage = 'Отправить';

  // Quick actions
  static const String findRecipe = 'Найти рецепт';
  static const String scanIngredients = 'Сканировать продукты';
  static const String calculateCalories = 'Посчитать калории';
  static const String scanPackaging = 'Сканировать упаковку';
  static const String createMealPlan = 'Составить меню';

  // Scanning
  static const String pointCameraAtIngredients = 'Наведите камеру на продукты';
  static const String pointCameraAtFood = 'Сфотографируйте готовое блюдо';
  static const String pointCameraAtPackaging = 'Сфотографируйте упаковку';
  static const String analyzing = 'Анализируем...';
  static const String ingredientsFound = 'Найденные продукты';
  static const String noIngredientsFound = 'Продукты не распознаны';
  static const String findRecipesWithIngredients = 'Найти рецепты';
  static const String retakePhoto = 'Переснять';

  // Nutrition
  static const String nutritionAnalysis = 'Анализ питательности';
  static const String estimatedCalories = 'Примерная калорийность';
  static const String disclaimer = 'Оценка приблизительная';

  // Meal planning
  static const String mealPlan = 'План питания';
  static const String generatePlan = 'Создать план';
  static const String daysCount = 'Количество дней';
  static const String targetCalories = 'Целевые калории';
  static const String dietaryRestrictions = 'Ограничения';
  static const String swapMeal = 'Заменить блюдо';
  static const String shoppingList = 'Список покупок';
  static const String savePlan = 'Сохранить план';

  // Errors
  static const String aiError = 'Ошибка AI';
  static const String tryAgain = 'Попробовать снова';
  static const String startNewConversation = 'Начать новый разговор';
}
```

---

**Previous Module:** [01_recipe_system.md](./01_recipe_system.md)
**Next Module:** [03_demigram_social.md](./03_demigram_social.md)
