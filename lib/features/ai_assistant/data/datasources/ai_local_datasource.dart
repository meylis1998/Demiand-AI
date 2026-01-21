import 'dart:convert';

import 'package:demiand_ai/features/ai_assistant/data/models/chat_message_model.dart';
import 'package:demiand_ai/features/ai_assistant/data/models/conversation_model.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Local data source for AI conversations
abstract class AiLocalDataSource {
  /// Gets all conversations
  Future<List<ConversationModel>> getConversations();

  /// Gets a conversation by ID
  Future<ConversationModel?> getConversation(String conversationId);

  /// Saves a conversation
  Future<void> saveConversation(ConversationModel conversation);

  /// Deletes a conversation
  Future<void> deleteConversation(String conversationId);

  /// Gets messages for a conversation
  Future<List<ChatMessageModel>> getMessages({
    required String conversationId,
    int limit = 50,
    int offset = 0,
  });

  /// Saves a message
  Future<void> saveMessage(ChatMessageModel message);

  /// Clears all conversations
  Future<void> clearAll();
}

/// Hive implementation of AiLocalDataSource
class AiLocalDataSourceImpl implements AiLocalDataSource {
  /// Creates an AiLocalDataSourceImpl
  AiLocalDataSourceImpl();

  static const String _conversationsBox = 'ai_conversations';
  static const String _messagesBox = 'ai_messages';

  Future<Box<String>> get _conversationsBoxInstance async =>
      Hive.openBox<String>(_conversationsBox);

  Future<Box<String>> get _messagesBoxInstance async =>
      Hive.openBox<String>(_messagesBox);

  @override
  Future<List<ConversationModel>> getConversations() async {
    final box = await _conversationsBoxInstance;
    final conversations = <ConversationModel>[];

    for (final key in box.keys) {
      final json = box.get(key);
      if (json != null) {
        conversations.add(
          ConversationModel.fromJson(
            jsonDecode(json) as Map<String, dynamic>,
          ),
        );
      }
    }

    // Sort by updated time, most recent first
    conversations.sort((a, b) {
      final aTime = a.updatedAt ?? a.createdAt;
      final bTime = b.updatedAt ?? b.createdAt;
      return bTime.compareTo(aTime);
    });

    return conversations;
  }

  @override
  Future<ConversationModel?> getConversation(String conversationId) async {
    final box = await _conversationsBoxInstance;
    final json = box.get(conversationId);

    if (json == null) return null;

    return ConversationModel.fromJson(
      jsonDecode(json) as Map<String, dynamic>,
    );
  }

  @override
  Future<void> saveConversation(ConversationModel conversation) async {
    final box = await _conversationsBoxInstance;
    await box.put(conversation.id, jsonEncode(conversation.toJson()));
  }

  @override
  Future<void> deleteConversation(String conversationId) async {
    final conversationsBox = await _conversationsBoxInstance;
    final messagesBox = await _messagesBoxInstance;

    await conversationsBox.delete(conversationId);

    // Delete all messages for this conversation
    final keysToDelete = <String>[];
    for (final key in messagesBox.keys) {
      if (key.toString().startsWith('$conversationId:')) {
        keysToDelete.add(key.toString());
      }
    }
    for (final key in keysToDelete) {
      await messagesBox.delete(key);
    }
  }

  @override
  Future<List<ChatMessageModel>> getMessages({
    required String conversationId,
    int limit = 50,
    int offset = 0,
  }) async {
    final box = await _messagesBoxInstance;
    final messages = <ChatMessageModel>[];

    for (final key in box.keys) {
      if (key.toString().startsWith('$conversationId:')) {
        final json = box.get(key);
        if (json != null) {
          messages.add(
            ChatMessageModel.fromJson(
              jsonDecode(json) as Map<String, dynamic>,
            ),
          );
        }
      }
    }

    // Sort by creation time
    messages.sort((a, b) => a.createdAt.compareTo(b.createdAt));

    // Apply pagination
    if (offset >= messages.length) return [];
    final end = (offset + limit).clamp(0, messages.length);
    return messages.sublist(offset, end);
  }

  @override
  Future<void> saveMessage(ChatMessageModel message) async {
    final box = await _messagesBoxInstance;
    final key = '${message.conversationId}:${message.id}';
    await box.put(key, jsonEncode(message.toJson()));
  }

  @override
  Future<void> clearAll() async {
    final conversationsBox = await _conversationsBoxInstance;
    final messagesBox = await _messagesBoxInstance;

    await conversationsBox.clear();
    await messagesBox.clear();
  }
}
