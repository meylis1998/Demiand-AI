import 'dart:async';

import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/ai_assistant/data/datasources/ai_local_datasource.dart';
import 'package:demiand_ai/features/ai_assistant/data/datasources/ai_remote_datasource.dart';
import 'package:demiand_ai/features/ai_assistant/data/models/chat_message_model.dart';
import 'package:demiand_ai/features/ai_assistant/data/models/conversation_model.dart';
import 'package:demiand_ai/features/ai_assistant/domain/entities/chat_message.dart';
import 'package:demiand_ai/features/ai_assistant/domain/entities/conversation.dart';
import 'package:demiand_ai/features/ai_assistant/domain/repositories/ai_repository.dart';
import 'package:fpdart/fpdart.dart';
import 'package:uuid/uuid.dart';

/// Implementation of AiRepository
class AiRepositoryImpl implements AiRepository {
  /// Creates an AiRepositoryImpl
  AiRepositoryImpl({
    required AiLocalDataSource localDataSource,
    required AiRemoteDataSource remoteDataSource,
  })  : _localDataSource = localDataSource,
        _remoteDataSource = remoteDataSource;

  final AiLocalDataSource _localDataSource;
  final AiRemoteDataSource _remoteDataSource;
  final _uuid = const Uuid();

  @override
  Future<Either<Failure, ChatMessage>> sendMessage({
    required String conversationId,
    required String message,
    List<MessageAttachment>? attachments,
  }) async {
    try {
      // Get conversation for context
      final conversation = await _localDataSource.getConversation(conversationId);
      final context = conversation?.context;

      // Create and save user message
      final userMessage = ChatMessageModel(
        id: _uuid.v4(),
        content: message,
        role: MessageRole.user,
        createdAt: DateTime.now(),
        conversationId: conversationId,
        attachments: attachments ?? const [],
      );
      await _localDataSource.saveMessage(userMessage);

      // Get message history for context
      final history = await _localDataSource.getMessages(
        conversationId: conversationId,
        limit: 20,
      );

      // Send to API and get response
      final response = await _remoteDataSource.sendMessage(
        conversationId: conversationId,
        message: message,
        history: history,
        attachments: attachments,
        context: context,
      );

      // Save assistant response
      await _localDataSource.saveMessage(response);

      // Update conversation
      if (conversation != null) {
        final updated = ConversationModel.fromEntity(
          conversation.copyWith(
            updatedAt: DateTime.now(),
            messages: [...history, userMessage, response],
          ),
        );
        await _localDataSource.saveConversation(updated);
      }

      return Right(response);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Stream<Either<Failure, ChatMessage>> sendMessageStream({
    required String conversationId,
    required String message,
    List<MessageAttachment>? attachments,
  }) async* {
    try {
      // Get conversation for context
      final conversation = await _localDataSource.getConversation(conversationId);
      final context = conversation?.context;

      // Create and save user message
      final userMessage = ChatMessageModel(
        id: _uuid.v4(),
        content: message,
        role: MessageRole.user,
        createdAt: DateTime.now(),
        conversationId: conversationId,
        attachments: attachments ?? const [],
      );
      await _localDataSource.saveMessage(userMessage);

      // Get message history for context
      final history = await _localDataSource.getMessages(
        conversationId: conversationId,
        limit: 20,
      );

      ChatMessageModel? lastMessage;

      // Stream response
      await for (final response in _remoteDataSource.sendMessageStream(
        conversationId: conversationId,
        message: message,
        history: history,
        attachments: attachments,
        context: context,
      )) {
        lastMessage = response;
        yield Right(response);
      }

      // Save final message
      if (lastMessage != null) {
        await _localDataSource.saveMessage(
          ChatMessageModel(
            id: lastMessage.id,
            content: lastMessage.content,
            role: lastMessage.role,
            createdAt: lastMessage.createdAt,
            conversationId: lastMessage.conversationId,
            isStreaming: false,
          ),
        );

        // Update conversation
        if (conversation != null) {
          final updated = ConversationModel.fromEntity(
            conversation.copyWith(
              updatedAt: DateTime.now(),
            ),
          );
          await _localDataSource.saveConversation(updated);
        }
      }
    } catch (e) {
      yield Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Conversation>>> getConversations() async {
    try {
      final conversations = await _localDataSource.getConversations();
      return Right(conversations);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Conversation>> getConversation(
    String conversationId,
  ) async {
    try {
      final conversation = await _localDataSource.getConversation(conversationId);
      if (conversation == null) {
        return const Left(CacheFailure('Conversation not found'));
      }

      // Load messages
      final messages = await _localDataSource.getMessages(
        conversationId: conversationId,
      );

      return Right(conversation.copyWith(messages: messages));
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Conversation>> createConversation({
    String? title,
    ConversationContext? context,
  }) async {
    try {
      final conversation = ConversationModel(
        id: _uuid.v4(),
        title: title ?? 'New Conversation',
        createdAt: DateTime.now(),
        context: context,
      );

      await _localDataSource.saveConversation(conversation);
      return Right(conversation);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Conversation>> updateConversation({
    required String conversationId,
    String? title,
    ConversationContext? context,
  }) async {
    try {
      final existing = await _localDataSource.getConversation(conversationId);
      if (existing == null) {
        return const Left(CacheFailure('Conversation not found'));
      }

      final updated = ConversationModel.fromEntity(
        existing.copyWith(
          title: title ?? existing.title,
          context: context ?? existing.context,
          updatedAt: DateTime.now(),
        ),
      );

      await _localDataSource.saveConversation(updated);
      return Right(updated);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteConversation(String conversationId) async {
    try {
      await _localDataSource.deleteConversation(conversationId);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<ChatMessage>>> getMessages({
    required String conversationId,
    int limit = 50,
    int offset = 0,
  }) async {
    try {
      final messages = await _localDataSource.getMessages(
        conversationId: conversationId,
        limit: limit,
        offset: offset,
      );
      return Right(messages);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> generateTitle(String conversationId) async {
    try {
      final messages = await _localDataSource.getMessages(
        conversationId: conversationId,
        limit: 10,
      );

      final title = await _remoteDataSource.generateTitle(messages);

      // Update conversation with new title
      await updateConversation(conversationId: conversationId, title: title);

      return Right(title);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<String>>> getSuggestedPrompts({
    ContextType? contextType,
    String? recipeId,
    String? deviceId,
  }) async {
    try {
      final prompts = await _remoteDataSource.getSuggestedPrompts(
        contextType: contextType,
        recipeId: recipeId,
        deviceId: deviceId,
      );
      return Right(prompts);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> clearHistory() async {
    try {
      await _localDataSource.clearAll();
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }
}
