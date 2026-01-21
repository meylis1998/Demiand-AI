import 'package:demiand_ai/features/ai_assistant/domain/entities/chat_message.dart';
import 'package:demiand_ai/features/ai_assistant/domain/entities/conversation.dart';
import 'package:equatable/equatable.dart';

/// State for the AI chat
class AiChatState extends Equatable {
  /// Creates an AiChatState
  const AiChatState({
    this.conversations = const [],
    this.currentConversation,
    this.messages = const [],
    this.suggestedPrompts = const [],
    this.status = AiChatStatus.initial,
    this.sendingStatus = SendingStatus.idle,
    this.error,
    this.streamingMessage,
  });

  /// List of all conversations
  final List<Conversation> conversations;

  /// Currently active conversation
  final Conversation? currentConversation;

  /// Messages in the current conversation
  final List<ChatMessage> messages;

  /// Suggested prompts for the current context
  final List<String> suggestedPrompts;

  /// Overall status of the chat
  final AiChatStatus status;

  /// Status of message sending
  final SendingStatus sendingStatus;

  /// Error message if any
  final String? error;

  /// Message being streamed
  final ChatMessage? streamingMessage;

  /// Whether currently sending a message
  bool get isSending => sendingStatus == SendingStatus.sending;

  /// Whether currently streaming a response
  bool get isStreaming => streamingMessage != null;

  /// Creates a copy with updated fields
  AiChatState copyWith({
    List<Conversation>? conversations,
    Conversation? currentConversation,
    List<ChatMessage>? messages,
    List<String>? suggestedPrompts,
    AiChatStatus? status,
    SendingStatus? sendingStatus,
    String? error,
    ChatMessage? streamingMessage,
    bool clearCurrentConversation = false,
    bool clearStreamingMessage = false,
    bool clearError = false,
  }) {
    return AiChatState(
      conversations: conversations ?? this.conversations,
      currentConversation: clearCurrentConversation
          ? null
          : currentConversation ?? this.currentConversation,
      messages: messages ?? this.messages,
      suggestedPrompts: suggestedPrompts ?? this.suggestedPrompts,
      status: status ?? this.status,
      sendingStatus: sendingStatus ?? this.sendingStatus,
      error: clearError ? null : error ?? this.error,
      streamingMessage: clearStreamingMessage
          ? null
          : streamingMessage ?? this.streamingMessage,
    );
  }

  @override
  List<Object?> get props => [
        conversations,
        currentConversation,
        messages,
        suggestedPrompts,
        status,
        sendingStatus,
        error,
        streamingMessage,
      ];
}

/// Status of the AI chat
enum AiChatStatus {
  /// Initial state
  initial,

  /// Loading data
  loading,

  /// Data loaded successfully
  loaded,

  /// Error occurred
  error,
}

/// Status of message sending
enum SendingStatus {
  /// Not sending
  idle,

  /// Currently sending
  sending,

  /// Message sent successfully
  sent,

  /// Sending failed
  failed,
}
