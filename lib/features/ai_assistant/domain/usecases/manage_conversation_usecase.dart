import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/ai_assistant/domain/entities/conversation.dart';
import 'package:demiand_ai/features/ai_assistant/domain/repositories/ai_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Use case for creating a conversation
class CreateConversationUseCase {
  /// Creates a CreateConversationUseCase
  const CreateConversationUseCase(this._repository);

  final AiRepository _repository;

  /// Creates a new conversation
  Future<Either<Failure, Conversation>> call({
    String? title,
    ConversationContext? context,
  }) {
    return _repository.createConversation(
      title: title,
      context: context,
    );
  }
}

/// Use case for updating a conversation
class UpdateConversationUseCase {
  /// Creates an UpdateConversationUseCase
  const UpdateConversationUseCase(this._repository);

  final AiRepository _repository;

  /// Updates a conversation
  Future<Either<Failure, Conversation>> call({
    required String conversationId,
    String? title,
    ConversationContext? context,
  }) {
    return _repository.updateConversation(
      conversationId: conversationId,
      title: title,
      context: context,
    );
  }
}

/// Use case for deleting a conversation
class DeleteConversationUseCase {
  /// Creates a DeleteConversationUseCase
  const DeleteConversationUseCase(this._repository);

  final AiRepository _repository;

  /// Deletes a conversation
  Future<Either<Failure, void>> call(String conversationId) {
    return _repository.deleteConversation(conversationId);
  }
}

/// Use case for clearing all conversation history
class ClearHistoryUseCase {
  /// Creates a ClearHistoryUseCase
  const ClearHistoryUseCase(this._repository);

  final AiRepository _repository;

  /// Clears all conversation history
  Future<Either<Failure, void>> call() {
    return _repository.clearHistory();
  }
}
