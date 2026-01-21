import 'package:demiand_ai/features/ai_assistant/data/models/chat_message_model.dart';
import 'package:demiand_ai/features/ai_assistant/domain/entities/chat_message.dart';
import 'package:demiand_ai/features/ai_assistant/domain/entities/conversation.dart';

/// Data model for Conversation
class ConversationModel extends Conversation {
  /// Creates a ConversationModel
  const ConversationModel({
    required super.id,
    required super.title,
    required super.createdAt,
    super.updatedAt,
    super.messages = const [],
    super.context,
    super.metadata = const {},
  });

  /// Creates a ConversationModel from JSON
  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    return ConversationModel(
      id: json['id'] as String,
      title: json['title'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
      messages: (json['messages'] as List<dynamic>?)
              ?.map((e) => ChatMessageModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      context: json['context'] != null
          ? ConversationContextModel.fromJson(
              json['context'] as Map<String, dynamic>,
            )
          : null,
      metadata: (json['metadata'] as Map<String, dynamic>?) ?? const {},
    );
  }

  /// Creates a ConversationModel from domain entity
  factory ConversationModel.fromEntity(Conversation conversation) {
    return ConversationModel(
      id: conversation.id,
      title: conversation.title,
      createdAt: conversation.createdAt,
      updatedAt: conversation.updatedAt,
      messages: conversation.messages,
      context: conversation.context,
      metadata: conversation.metadata,
    );
  }

  /// Converts to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'messages': messages
          .map((e) => ChatMessageModel.fromEntity(e).toJson())
          .toList(),
      'context': context != null
          ? ConversationContextModel.fromEntity(context!).toJson()
          : null,
      'metadata': metadata,
    };
  }
}

/// Data model for ConversationContext
class ConversationContextModel extends ConversationContext {
  /// Creates a ConversationContextModel
  const ConversationContextModel({
    required super.type,
    super.recipeId,
    super.deviceId,
    super.additionalData = const {},
  });

  /// Creates a ConversationContextModel from JSON
  factory ConversationContextModel.fromJson(Map<String, dynamic> json) {
    return ConversationContextModel(
      type: ContextType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => ContextType.general,
      ),
      recipeId: json['recipe_id'] as String?,
      deviceId: json['device_id'] as String?,
      additionalData:
          (json['additional_data'] as Map<String, dynamic>?) ?? const {},
    );
  }

  /// Creates a ConversationContextModel from domain entity
  factory ConversationContextModel.fromEntity(ConversationContext context) {
    return ConversationContextModel(
      type: context.type,
      recipeId: context.recipeId,
      deviceId: context.deviceId,
      additionalData: context.additionalData,
    );
  }

  /// Converts to JSON
  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'recipe_id': recipeId,
      'device_id': deviceId,
      'additional_data': additionalData,
    };
  }
}
