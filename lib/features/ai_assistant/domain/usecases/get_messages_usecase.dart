import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/ai_assistant/domain/entities/chat_message.dart';
import 'package:demiand_ai/features/ai_assistant/domain/repositories/ai_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Use case for getting conversation messages
class GetMessagesUseCase {
  /// Creates a GetMessagesUseCase
  const GetMessagesUseCase(this._repository);

  final AiRepository _repository;

  /// Gets messages for a conversation
  Future<Either<Failure, List<ChatMessage>>> call({
    required String conversationId,
    int limit = 50,
    int offset = 0,
  }) {
    return _repository.getMessages(
      conversationId: conversationId,
      limit: limit,
      offset: offset,
    );
  }
}
