import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/ai_assistant/domain/entities/conversation.dart';
import 'package:demiand_ai/features/ai_assistant/domain/repositories/ai_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Use case for getting all conversations
class GetConversationsUseCase {
  /// Creates a GetConversationsUseCase
  const GetConversationsUseCase(this._repository);

  final AiRepository _repository;

  /// Gets all conversations
  Future<Either<Failure, List<Conversation>>> call() {
    return _repository.getConversations();
  }
}

/// Use case for getting a specific conversation
class GetConversationUseCase {
  /// Creates a GetConversationUseCase
  const GetConversationUseCase(this._repository);

  final AiRepository _repository;

  /// Gets a conversation by ID
  Future<Either<Failure, Conversation>> call(String conversationId) {
    return _repository.getConversation(conversationId);
  }
}
