import 'package:demiand_ai/features/ai_assistant/domain/entities/chat_message.dart';

/// Data model for ChatMessage
class ChatMessageModel extends ChatMessage {
  /// Creates a ChatMessageModel
  const ChatMessageModel({
    required super.id,
    required super.content,
    required super.role,
    required super.createdAt,
    super.conversationId,
    super.metadata = const {},
    super.isStreaming = false,
    super.attachments = const [],
  });

  /// Creates a ChatMessageModel from JSON
  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatMessageModel(
      id: json['id'] as String,
      content: json['content'] as String,
      role: MessageRole.values.firstWhere(
        (e) => e.name == json['role'],
        orElse: () => MessageRole.assistant,
      ),
      createdAt: DateTime.parse(json['created_at'] as String),
      conversationId: json['conversation_id'] as String?,
      metadata: (json['metadata'] as Map<String, dynamic>?) ?? const {},
      isStreaming: (json['is_streaming'] as bool?) ?? false,
      attachments: (json['attachments'] as List<dynamic>?)
              ?.map((e) => MessageAttachmentModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }

  /// Creates a ChatMessageModel from domain entity
  factory ChatMessageModel.fromEntity(ChatMessage message) {
    return ChatMessageModel(
      id: message.id,
      content: message.content,
      role: message.role,
      createdAt: message.createdAt,
      conversationId: message.conversationId,
      metadata: message.metadata,
      isStreaming: message.isStreaming,
      attachments: message.attachments,
    );
  }

  /// Converts to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'role': role.name,
      'created_at': createdAt.toIso8601String(),
      'conversation_id': conversationId,
      'metadata': metadata,
      'is_streaming': isStreaming,
      'attachments': attachments
          .map((e) => MessageAttachmentModel.fromEntity(e).toJson())
          .toList(),
    };
  }
}

/// Data model for MessageAttachment
class MessageAttachmentModel extends MessageAttachment {
  /// Creates a MessageAttachmentModel
  const MessageAttachmentModel({
    required super.id,
    required super.type,
    required super.url,
    super.name,
    super.mimeType,
    super.size,
    super.metadata = const {},
  });

  /// Creates a MessageAttachmentModel from JSON
  factory MessageAttachmentModel.fromJson(Map<String, dynamic> json) {
    return MessageAttachmentModel(
      id: json['id'] as String,
      type: AttachmentType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => AttachmentType.file,
      ),
      url: json['url'] as String,
      name: json['name'] as String?,
      mimeType: json['mime_type'] as String?,
      size: json['size'] as int?,
      metadata: (json['metadata'] as Map<String, dynamic>?) ?? const {},
    );
  }

  /// Creates a MessageAttachmentModel from domain entity
  factory MessageAttachmentModel.fromEntity(MessageAttachment attachment) {
    return MessageAttachmentModel(
      id: attachment.id,
      type: attachment.type,
      url: attachment.url,
      name: attachment.name,
      mimeType: attachment.mimeType,
      size: attachment.size,
      metadata: attachment.metadata,
    );
  }

  /// Converts to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'url': url,
      'name': name,
      'mime_type': mimeType,
      'size': size,
      'metadata': metadata,
    };
  }
}
