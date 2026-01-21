import 'package:demiand_ai/features/ai_assistant/domain/entities/chat_message.dart';
import 'package:equatable/equatable.dart';

/// Represents a chat conversation with the AI assistant
class Conversation extends Equatable {
  /// Creates a Conversation
  const Conversation({
    required this.id,
    required this.title,
    required this.createdAt,
    this.updatedAt,
    this.messages = const [],
    this.context,
    this.metadata = const {},
  });

  /// Unique conversation identifier
  final String id;

  /// Conversation title
  final String title;

  /// When the conversation was created
  final DateTime createdAt;

  /// When the conversation was last updated
  final DateTime? updatedAt;

  /// List of messages in the conversation
  final List<ChatMessage> messages;

  /// Conversation context (e.g., recipe being discussed)
  final ConversationContext? context;

  /// Additional metadata
  final Map<String, dynamic> metadata;

  /// Gets the last message in the conversation
  ChatMessage? get lastMessage => messages.isNotEmpty ? messages.last : null;

  /// Gets the number of messages
  int get messageCount => messages.length;

  /// Whether the conversation is empty
  bool get isEmpty => messages.isEmpty;

  /// Creates a new conversation
  factory Conversation.create({
    required String id,
    String? title,
    ConversationContext? context,
  }) {
    return Conversation(
      id: id,
      title: title ?? 'New Conversation',
      createdAt: DateTime.now(),
      context: context,
    );
  }

  /// Creates a copy with updated fields
  Conversation copyWith({
    String? id,
    String? title,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<ChatMessage>? messages,
    ConversationContext? context,
    Map<String, dynamic>? metadata,
  }) {
    return Conversation(
      id: id ?? this.id,
      title: title ?? this.title,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      messages: messages ?? this.messages,
      context: context ?? this.context,
      metadata: metadata ?? this.metadata,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        createdAt,
        updatedAt,
        messages,
        context,
        metadata,
      ];
}

/// Context for a conversation
class ConversationContext extends Equatable {
  /// Creates a ConversationContext
  const ConversationContext({
    required this.type,
    this.recipeId,
    this.deviceId,
    this.additionalData = const {},
  });

  /// Type of context
  final ContextType type;

  /// Recipe ID if recipe-related
  final String? recipeId;

  /// Device ID if device-related
  final String? deviceId;

  /// Additional context data
  final Map<String, dynamic> additionalData;

  /// Creates a recipe context
  factory ConversationContext.recipe(String recipeId) {
    return ConversationContext(
      type: ContextType.recipe,
      recipeId: recipeId,
    );
  }

  /// Creates a device context
  factory ConversationContext.device(String deviceId) {
    return ConversationContext(
      type: ContextType.device,
      deviceId: deviceId,
    );
  }

  /// Creates a general cooking context
  factory ConversationContext.cooking() {
    return const ConversationContext(type: ContextType.cooking);
  }

  @override
  List<Object?> get props => [type, recipeId, deviceId, additionalData];
}

/// Types of conversation context
enum ContextType {
  /// General conversation
  general,

  /// Recipe-related conversation
  recipe,

  /// Device-related conversation
  device,

  /// Cooking help
  cooking,

  /// Meal planning
  mealPlanning,

  /// Shopping assistance
  shopping,
}
