import 'dart:async';

import 'package:demiand_ai/features/ai_assistant/data/models/chat_message_model.dart';
import 'package:demiand_ai/features/ai_assistant/domain/entities/chat_message.dart';
import 'package:demiand_ai/features/ai_assistant/domain/entities/conversation.dart';
import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';

/// Remote data source for AI assistant API
abstract class AiRemoteDataSource {
  /// Sends a message and gets a response
  Future<ChatMessageModel> sendMessage({
    required String conversationId,
    required String message,
    required List<ChatMessageModel> history,
    List<MessageAttachment>? attachments,
    ConversationContext? context,
  });

  /// Sends a message and streams the response
  Stream<ChatMessageModel> sendMessageStream({
    required String conversationId,
    required String message,
    required List<ChatMessageModel> history,
    List<MessageAttachment>? attachments,
    ConversationContext? context,
  });

  /// Generates a title for a conversation
  Future<String> generateTitle(List<ChatMessageModel> messages);

  /// Gets suggested prompts
  Future<List<String>> getSuggestedPrompts({
    ContextType? contextType,
    String? recipeId,
    String? deviceId,
  });
}

/// Implementation of AiRemoteDataSource
class AiRemoteDataSourceImpl implements AiRemoteDataSource {
  /// Creates an AiRemoteDataSourceImpl
  AiRemoteDataSourceImpl({
    required Dio dio,
  }) : _dio = dio;

  final Dio _dio;
  final _uuid = const Uuid();

  @override
  Future<ChatMessageModel> sendMessage({
    required String conversationId,
    required String message,
    required List<ChatMessageModel> history,
    List<MessageAttachment>? attachments,
    ConversationContext? context,
  }) async {
    // TODO: Implement actual API call when backend is ready
    // For now, return a mock response
    await Future<void>.delayed(const Duration(seconds: 1));

    return ChatMessageModel(
      id: _uuid.v4(),
      content: _getMockResponse(message, context),
      role: MessageRole.assistant,
      createdAt: DateTime.now(),
      conversationId: conversationId,
    );
  }

  @override
  Stream<ChatMessageModel> sendMessageStream({
    required String conversationId,
    required String message,
    required List<ChatMessageModel> history,
    List<MessageAttachment>? attachments,
    ConversationContext? context,
  }) async* {
    // TODO: Implement actual streaming API call when backend is ready
    // For now, simulate streaming with chunks
    final response = _getMockResponse(message, context);
    final words = response.split(' ');
    final messageId = _uuid.v4();
    var currentContent = '';

    for (var i = 0; i < words.length; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
      currentContent += (i > 0 ? ' ' : '') + words[i];

      yield ChatMessageModel(
        id: messageId,
        content: currentContent,
        role: MessageRole.assistant,
        createdAt: DateTime.now(),
        conversationId: conversationId,
        isStreaming: i < words.length - 1,
      );
    }
  }

  @override
  Future<String> generateTitle(List<ChatMessageModel> messages) async {
    // TODO: Implement actual API call for title generation
    await Future<void>.delayed(const Duration(milliseconds: 500));

    if (messages.isEmpty) {
      return 'New Conversation';
    }

    // Take first user message and create a title
    final firstUserMessage = messages.firstWhere(
      (m) => m.role == MessageRole.user,
      orElse: () => messages.first,
    );

    final content = firstUserMessage.content;
    if (content.length <= 30) {
      return content;
    }
    return '${content.substring(0, 27)}...';
  }

  @override
  Future<List<String>> getSuggestedPrompts({
    ContextType? contextType,
    String? recipeId,
    String? deviceId,
  }) async {
    // TODO: Implement actual API call for suggestions
    await Future<void>.delayed(const Duration(milliseconds: 300));

    switch (contextType) {
      case ContextType.recipe:
        return [
          'What are the nutritional facts?',
          'How can I make this healthier?',
          'What are good substitutions?',
          'Can I meal prep this recipe?',
        ];
      case ContextType.device:
        return [
          'How do I clean this device?',
          'What recipes work best with this?',
          'How do I troubleshoot issues?',
          'What are the optimal settings?',
        ];
      case ContextType.cooking:
        return [
          'What should I cook for dinner?',
          'How do I improve my knife skills?',
          'What are essential pantry staples?',
          'How do I meal plan for the week?',
        ];
      case ContextType.mealPlanning:
        return [
          'Create a weekly meal plan',
          'Suggest healthy lunch options',
          'Plan meals for a family of 4',
          'Budget-friendly meal ideas',
        ];
      case ContextType.shopping:
        return [
          'Create a shopping list',
          'What produce is in season?',
          'How to store fresh vegetables?',
          'Best meat cuts for grilling',
        ];
      case ContextType.general:
      case null:
        return [
          'Help me plan dinner',
          'What can I make with chicken?',
          'Suggest a quick recipe',
          'How do I use my slow cooker?',
        ];
    }
  }

  String _getMockResponse(String message, ConversationContext? context) {
    final lowerMessage = message.toLowerCase();

    if (lowerMessage.contains('recipe') || lowerMessage.contains('cook')) {
      return "I'd be happy to help with your cooking! Based on what you're asking, "
          'I can suggest some great recipes. Would you like me to recommend '
          'something based on ingredients you have, or do you have a specific '
          'cuisine in mind?';
    }

    if (lowerMessage.contains('device') || lowerMessage.contains('appliance')) {
      return 'I can help you with your kitchen devices! To give you the best '
          'assistance, could you tell me which device you need help with? '
          'I can provide setup guides, troubleshooting tips, or recipe '
          'recommendations optimized for your equipment.';
    }

    if (lowerMessage.contains('meal') || lowerMessage.contains('plan')) {
      return "Meal planning is a great way to save time and eat healthier! "
          "I can help you create a personalized meal plan. Would you like me "
          "to consider any dietary restrictions, cooking skill level, or "
          "time constraints for your meals?";
    }

    return "Thank you for your message! I'm your AI kitchen assistant. "
        'I can help you with recipes, cooking techniques, meal planning, '
        'shopping lists, and using your smart kitchen devices. '
        'What would you like to explore today?';
  }
}
