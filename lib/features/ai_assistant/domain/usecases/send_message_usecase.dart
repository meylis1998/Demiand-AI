import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/ai_assistant/domain/entities/chat_message.dart';
import 'package:demiand_ai/features/ai_assistant/domain/repositories/ai_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Use case for sending a message to the AI assistant
class SendMessageUseCase {
  /// Creates a SendMessageUseCase
  const SendMessageUseCase(this._repository);

  final AiRepository _repository;

  /// Sends a message and returns the response
  Future<Either<Failure, ChatMessage>> call({
    required String conversationId,
    required String message,
    List<MessageAttachment>? attachments,
  }) {
    return _repository.sendMessage(
      conversationId: conversationId,
      message: message,
      attachments: attachments,
    );
  }

  /// Sends a message and streams the response
  Stream<Either<Failure, ChatMessage>> stream({
    required String conversationId,
    required String message,
    List<MessageAttachment>? attachments,
  }) {
    return _repository.sendMessageStream(
      conversationId: conversationId,
      message: message,
      attachments: attachments,
    );
  }
}
