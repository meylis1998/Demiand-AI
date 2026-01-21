import 'dart:async';

import 'package:demiand_ai/features/ai_assistant/domain/entities/chat_message.dart';
import 'package:demiand_ai/features/ai_assistant/domain/entities/conversation.dart';
import 'package:demiand_ai/features/ai_assistant/domain/usecases/get_conversations_usecase.dart';
import 'package:demiand_ai/features/ai_assistant/domain/usecases/get_messages_usecase.dart';
import 'package:demiand_ai/features/ai_assistant/domain/usecases/get_suggested_prompts_usecase.dart';
import 'package:demiand_ai/features/ai_assistant/domain/usecases/manage_conversation_usecase.dart';
import 'package:demiand_ai/features/ai_assistant/domain/usecases/send_message_usecase.dart';
import 'package:demiand_ai/features/ai_assistant/presentation/cubit/ai_chat_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Cubit for AI chat functionality
class AiChatCubit extends Cubit<AiChatState> {
  /// Creates an AiChatCubit
  AiChatCubit({
    required SendMessageUseCase sendMessageUseCase,
    required GetConversationsUseCase getConversationsUseCase,
    required GetConversationUseCase getConversationUseCase,
    required CreateConversationUseCase createConversationUseCase,
    required UpdateConversationUseCase updateConversationUseCase,
    required DeleteConversationUseCase deleteConversationUseCase,
    required GetMessagesUseCase getMessagesUseCase,
    required GetSuggestedPromptsUseCase getSuggestedPromptsUseCase,
    required ClearHistoryUseCase clearHistoryUseCase,
  })  : _sendMessageUseCase = sendMessageUseCase,
        _getConversationsUseCase = getConversationsUseCase,
        _getConversationUseCase = getConversationUseCase,
        _createConversationUseCase = createConversationUseCase,
        _updateConversationUseCase = updateConversationUseCase,
        _deleteConversationUseCase = deleteConversationUseCase,
        _getMessagesUseCase = getMessagesUseCase,
        _getSuggestedPromptsUseCase = getSuggestedPromptsUseCase,
        _clearHistoryUseCase = clearHistoryUseCase,
        super(const AiChatState());

  final SendMessageUseCase _sendMessageUseCase;
  final GetConversationsUseCase _getConversationsUseCase;
  final GetConversationUseCase _getConversationUseCase;
  final CreateConversationUseCase _createConversationUseCase;
  final UpdateConversationUseCase _updateConversationUseCase;
  final DeleteConversationUseCase _deleteConversationUseCase;
  final GetMessagesUseCase _getMessagesUseCase;
  final GetSuggestedPromptsUseCase _getSuggestedPromptsUseCase;
  final ClearHistoryUseCase _clearHistoryUseCase;

  StreamSubscription<dynamic>? _messageStreamSubscription;

  /// Loads all conversations
  Future<void> loadConversations() async {
    emit(state.copyWith(status: AiChatStatus.loading));

    final result = await _getConversationsUseCase();

    result.fold(
      (failure) => emit(state.copyWith(
        status: AiChatStatus.error,
        error: failure.message,
      )),
      (conversations) => emit(state.copyWith(
        status: AiChatStatus.loaded,
        conversations: conversations,
      )),
    );
  }

  /// Creates a new conversation and sets it as current
  Future<void> createConversation({
    String? title,
    ConversationContext? context,
  }) async {
    emit(state.copyWith(status: AiChatStatus.loading));

    final result = await _createConversationUseCase(
      title: title,
      context: context,
    );

    result.fold(
      (failure) => emit(state.copyWith(
        status: AiChatStatus.error,
        error: failure.message,
      )),
      (conversation) {
        final updatedConversations = [conversation, ...state.conversations];
        emit(state.copyWith(
          status: AiChatStatus.loaded,
          conversations: updatedConversations,
          currentConversation: conversation,
          messages: [],
        ));
        _loadSuggestedPrompts(context?.type);
      },
    );
  }

  /// Selects a conversation and loads its messages
  Future<void> selectConversation(String conversationId) async {
    emit(state.copyWith(status: AiChatStatus.loading));

    final result = await _getConversationUseCase(conversationId);

    result.fold(
      (failure) => emit(state.copyWith(
        status: AiChatStatus.error,
        error: failure.message,
      )),
      (conversation) {
        emit(state.copyWith(
          status: AiChatStatus.loaded,
          currentConversation: conversation,
          messages: conversation.messages,
        ));
        _loadSuggestedPrompts(conversation.context?.type);
      },
    );
  }

  /// Sends a message in the current conversation
  Future<void> sendMessage(
    String message, {
    List<MessageAttachment>? attachments,
    bool useStreaming = true,
  }) async {
    if (state.currentConversation == null || state.isSending) return;

    final conversationId = state.currentConversation!.id;

    // Add user message to UI immediately
    final userMessage = ChatMessage.user(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: message,
      conversationId: conversationId,
      attachments: attachments,
    );

    emit(state.copyWith(
      messages: [...state.messages, userMessage],
      sendingStatus: SendingStatus.sending,
      clearError: true,
    ));

    if (useStreaming) {
      await _sendWithStreaming(conversationId, message, attachments);
    } else {
      await _sendWithoutStreaming(conversationId, message, attachments);
    }
  }

  Future<void> _sendWithStreaming(
    String conversationId,
    String message,
    List<MessageAttachment>? attachments,
  ) async {
    await _messageStreamSubscription?.cancel();

    _messageStreamSubscription = _sendMessageUseCase
        .stream(
      conversationId: conversationId,
      message: message,
      attachments: attachments,
    )
        .listen(
      (result) {
        result.fold(
          (failure) => emit(state.copyWith(
            sendingStatus: SendingStatus.failed,
            error: failure.message,
            clearStreamingMessage: true,
          )),
          (assistantMessage) {
            if (assistantMessage.isStreaming) {
              emit(state.copyWith(
                streamingMessage: assistantMessage,
              ));
            } else {
              // Streaming complete, add final message
              emit(state.copyWith(
                messages: [...state.messages, assistantMessage],
                sendingStatus: SendingStatus.sent,
                clearStreamingMessage: true,
              ));
            }
          },
        );
      },
      onError: (Object error) {
        emit(state.copyWith(
          sendingStatus: SendingStatus.failed,
          error: error.toString(),
          clearStreamingMessage: true,
        ));
      },
      onDone: () {
        if (state.sendingStatus == SendingStatus.sending) {
          emit(state.copyWith(sendingStatus: SendingStatus.sent));
        }
      },
    );
  }

  Future<void> _sendWithoutStreaming(
    String conversationId,
    String message,
    List<MessageAttachment>? attachments,
  ) async {
    final result = await _sendMessageUseCase(
      conversationId: conversationId,
      message: message,
      attachments: attachments,
    );

    result.fold(
      (failure) => emit(state.copyWith(
        sendingStatus: SendingStatus.failed,
        error: failure.message,
      )),
      (assistantMessage) => emit(state.copyWith(
        messages: [...state.messages, assistantMessage],
        sendingStatus: SendingStatus.sent,
      )),
    );
  }

  /// Deletes a conversation
  Future<void> deleteConversation(String conversationId) async {
    final result = await _deleteConversationUseCase(conversationId);

    result.fold(
      (failure) => emit(state.copyWith(error: failure.message)),
      (_) {
        final updatedConversations = state.conversations
            .where((c) => c.id != conversationId)
            .toList();

        final clearCurrent =
            state.currentConversation?.id == conversationId;

        emit(state.copyWith(
          conversations: updatedConversations,
          clearCurrentConversation: clearCurrent,
          messages: clearCurrent ? [] : null,
        ));
      },
    );
  }

  /// Updates conversation title
  Future<void> updateConversationTitle(
    String conversationId,
    String title,
  ) async {
    final result = await _updateConversationUseCase(
      conversationId: conversationId,
      title: title,
    );

    result.fold(
      (failure) => emit(state.copyWith(error: failure.message)),
      (updated) {
        final updatedConversations = state.conversations.map((c) {
          return c.id == conversationId ? updated : c;
        }).toList();

        emit(state.copyWith(
          conversations: updatedConversations,
          currentConversation:
              state.currentConversation?.id == conversationId
                  ? updated
                  : null,
        ));
      },
    );
  }

  /// Clears all conversation history
  Future<void> clearHistory() async {
    final result = await _clearHistoryUseCase();

    result.fold(
      (failure) => emit(state.copyWith(error: failure.message)),
      (_) => emit(state.copyWith(
        conversations: [],
        clearCurrentConversation: true,
        messages: [],
      )),
    );
  }

  /// Clears current conversation selection
  void clearCurrentConversation() {
    emit(state.copyWith(
      clearCurrentConversation: true,
      messages: [],
    ));
  }

  /// Loads suggested prompts for a context
  Future<void> _loadSuggestedPrompts(ContextType? contextType) async {
    final result = await _getSuggestedPromptsUseCase(
      contextType: contextType,
    );

    result.fold(
      (_) {}, // Ignore errors for suggestions
      (prompts) => emit(state.copyWith(suggestedPrompts: prompts)),
    );
  }

  /// Clears error state
  void clearError() {
    emit(state.copyWith(clearError: true));
  }

  @override
  Future<void> close() {
    _messageStreamSubscription?.cancel();
    return super.close();
  }
}
