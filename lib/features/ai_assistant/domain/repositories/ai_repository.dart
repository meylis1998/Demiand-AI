import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/ai_assistant/domain/entities/chat_message.dart';
import 'package:demiand_ai/features/ai_assistant/domain/entities/conversation.dart';
import 'package:fpdart/fpdart.dart';

/// Repository interface for AI assistant operations
abstract class AiRepository {
  /// Sends a message and gets a response
  Future<Either<Failure, ChatMessage>> sendMessage({
    required String conversationId,
    required String message,
    List<MessageAttachment>? attachments,
  });

  /// Sends a message and streams the response
  Stream<Either<Failure, ChatMessage>> sendMessageStream({
    required String conversationId,
    required String message,
    List<MessageAttachment>? attachments,
  });

  /// Gets all conversations
  Future<Either<Failure, List<Conversation>>> getConversations();

  /// Gets a specific conversation by ID
  Future<Either<Failure, Conversation>> getConversation(String conversationId);

  /// Creates a new conversation
  Future<Either<Failure, Conversation>> createConversation({
    String? title,
    ConversationContext? context,
  });

  /// Updates a conversation
  Future<Either<Failure, Conversation>> updateConversation({
    required String conversationId,
    String? title,
    ConversationContext? context,
  });

  /// Deletes a conversation
  Future<Either<Failure, void>> deleteConversation(String conversationId);

  /// Gets conversation history (messages)
  Future<Either<Failure, List<ChatMessage>>> getMessages({
    required String conversationId,
    int limit = 50,
    int offset = 0,
  });

  /// Generates a title for a conversation based on its content
  Future<Either<Failure, String>> generateTitle(String conversationId);

  /// Gets suggested prompts based on context
  Future<Either<Failure, List<String>>> getSuggestedPrompts({
    ContextType? contextType,
    String? recipeId,
    String? deviceId,
  });

  /// Clears all conversation history
  Future<Either<Failure, void>> clearHistory();
}
