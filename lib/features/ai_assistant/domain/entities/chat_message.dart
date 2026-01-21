import 'package:equatable/equatable.dart';

/// Represents a message in a chat conversation
class ChatMessage extends Equatable {
  /// Creates a ChatMessage
  const ChatMessage({
    required this.id,
    required this.content,
    required this.role,
    required this.createdAt,
    this.conversationId,
    this.metadata = const {},
    this.isStreaming = false,
    this.attachments = const [],
  });

  /// Unique message identifier
  final String id;

  /// Message content
  final String content;

  /// Who sent the message (user or assistant)
  final MessageRole role;

  /// When the message was created
  final DateTime createdAt;

  /// Parent conversation ID
  final String? conversationId;

  /// Additional metadata
  final Map<String, dynamic> metadata;

  /// Whether the message is currently streaming
  final bool isStreaming;

  /// Message attachments (images, recipes, etc.)
  final List<MessageAttachment> attachments;

  /// Whether this is a user message
  bool get isUserMessage => role == MessageRole.user;

  /// Whether this is an assistant message
  bool get isAssistantMessage => role == MessageRole.assistant;

  /// Whether this is a system message
  bool get isSystemMessage => role == MessageRole.system;

  /// Creates a user message
  factory ChatMessage.user({
    required String id,
    required String content,
    String? conversationId,
    List<MessageAttachment>? attachments,
  }) {
    return ChatMessage(
      id: id,
      content: content,
      role: MessageRole.user,
      createdAt: DateTime.now(),
      conversationId: conversationId,
      attachments: attachments ?? const [],
    );
  }

  /// Creates an assistant message
  factory ChatMessage.assistant({
    required String id,
    required String content,
    String? conversationId,
    bool isStreaming = false,
    List<MessageAttachment>? attachments,
  }) {
    return ChatMessage(
      id: id,
      content: content,
      role: MessageRole.assistant,
      createdAt: DateTime.now(),
      conversationId: conversationId,
      isStreaming: isStreaming,
      attachments: attachments ?? const [],
    );
  }

  /// Creates a copy with updated fields
  ChatMessage copyWith({
    String? id,
    String? content,
    MessageRole? role,
    DateTime? createdAt,
    String? conversationId,
    Map<String, dynamic>? metadata,
    bool? isStreaming,
    List<MessageAttachment>? attachments,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      content: content ?? this.content,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      conversationId: conversationId ?? this.conversationId,
      metadata: metadata ?? this.metadata,
      isStreaming: isStreaming ?? this.isStreaming,
      attachments: attachments ?? this.attachments,
    );
  }

  @override
  List<Object?> get props => [
        id,
        content,
        role,
        createdAt,
        conversationId,
        metadata,
        isStreaming,
        attachments,
      ];
}

/// Message sender role
enum MessageRole {
  /// Message from the user
  user,

  /// Message from the AI assistant
  assistant,

  /// System message
  system,
}

/// Attachment in a message
class MessageAttachment extends Equatable {
  /// Creates a MessageAttachment
  const MessageAttachment({
    required this.id,
    required this.type,
    required this.url,
    this.name,
    this.mimeType,
    this.size,
    this.metadata = const {},
  });

  /// Unique identifier
  final String id;

  /// Attachment type
  final AttachmentType type;

  /// URL to the attachment
  final String url;

  /// Display name
  final String? name;

  /// MIME type
  final String? mimeType;

  /// File size in bytes
  final int? size;

  /// Additional metadata
  final Map<String, dynamic> metadata;

  @override
  List<Object?> get props => [id, type, url, name, mimeType, size, metadata];
}

/// Types of message attachments
enum AttachmentType {
  /// Image attachment
  image,

  /// Recipe reference
  recipe,

  /// Device reference
  device,

  /// Link/URL
  link,

  /// File attachment
  file,
}
