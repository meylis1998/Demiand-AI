import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/ai_assistant/domain/entities/chat_message.dart';
import 'package:demiand_ai/features/ai_assistant/domain/entities/conversation.dart';
import 'package:demiand_ai/features/ai_assistant/domain/usecases/get_conversations_usecase.dart';
import 'package:demiand_ai/features/ai_assistant/domain/usecases/get_messages_usecase.dart';
import 'package:demiand_ai/features/ai_assistant/domain/usecases/get_suggested_prompts_usecase.dart';
import 'package:demiand_ai/features/ai_assistant/domain/usecases/manage_conversation_usecase.dart';
import 'package:demiand_ai/features/ai_assistant/domain/usecases/send_message_usecase.dart';
import 'package:demiand_ai/features/ai_assistant/presentation/cubit/ai_chat_cubit.dart';
import 'package:demiand_ai/features/ai_assistant/presentation/cubit/ai_chat_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockSendMessageUseCase extends Mock implements SendMessageUseCase {}

class MockGetConversationsUseCase extends Mock
    implements GetConversationsUseCase {}

class MockGetConversationUseCase extends Mock
    implements GetConversationUseCase {}

class MockCreateConversationUseCase extends Mock
    implements CreateConversationUseCase {}

class MockUpdateConversationUseCase extends Mock
    implements UpdateConversationUseCase {}

class MockDeleteConversationUseCase extends Mock
    implements DeleteConversationUseCase {}

class MockGetMessagesUseCase extends Mock implements GetMessagesUseCase {}

class MockGetSuggestedPromptsUseCase extends Mock
    implements GetSuggestedPromptsUseCase {}

class MockClearHistoryUseCase extends Mock implements ClearHistoryUseCase {}

void main() {
  late MockSendMessageUseCase mockSendMessageUseCase;
  late MockGetConversationsUseCase mockGetConversationsUseCase;
  late MockGetConversationUseCase mockGetConversationUseCase;
  late MockCreateConversationUseCase mockCreateConversationUseCase;
  late MockUpdateConversationUseCase mockUpdateConversationUseCase;
  late MockDeleteConversationUseCase mockDeleteConversationUseCase;
  late MockGetMessagesUseCase mockGetMessagesUseCase;
  late MockGetSuggestedPromptsUseCase mockGetSuggestedPromptsUseCase;
  late MockClearHistoryUseCase mockClearHistoryUseCase;

  setUp(() {
    mockSendMessageUseCase = MockSendMessageUseCase();
    mockGetConversationsUseCase = MockGetConversationsUseCase();
    mockGetConversationUseCase = MockGetConversationUseCase();
    mockCreateConversationUseCase = MockCreateConversationUseCase();
    mockUpdateConversationUseCase = MockUpdateConversationUseCase();
    mockDeleteConversationUseCase = MockDeleteConversationUseCase();
    mockGetMessagesUseCase = MockGetMessagesUseCase();
    mockGetSuggestedPromptsUseCase = MockGetSuggestedPromptsUseCase();
    mockClearHistoryUseCase = MockClearHistoryUseCase();
  });

  AiChatCubit buildCubit() {
    return AiChatCubit(
      sendMessageUseCase: mockSendMessageUseCase,
      getConversationsUseCase: mockGetConversationsUseCase,
      getConversationUseCase: mockGetConversationUseCase,
      createConversationUseCase: mockCreateConversationUseCase,
      updateConversationUseCase: mockUpdateConversationUseCase,
      deleteConversationUseCase: mockDeleteConversationUseCase,
      getMessagesUseCase: mockGetMessagesUseCase,
      getSuggestedPromptsUseCase: mockGetSuggestedPromptsUseCase,
      clearHistoryUseCase: mockClearHistoryUseCase,
    );
  }

  final tConversation = Conversation(
    id: 'conv-1',
    title: 'Test Conversation',
    messages: [],
    createdAt: DateTime(2024, 1, 1),
    updatedAt: DateTime(2024, 1, 1),
  );

  final tConversation2 = Conversation(
    id: 'conv-2',
    title: 'Another Conversation',
    messages: [],
    createdAt: DateTime(2024, 1, 2),
    updatedAt: DateTime(2024, 1, 2),
  );

  final tMessage = ChatMessage(
    id: 'msg-1',
    content: 'Hello AI',
    role: MessageRole.user,
    conversationId: 'conv-1',
    createdAt: DateTime(2024, 1, 1),
  );

  final tAssistantMessage = ChatMessage(
    id: 'msg-2',
    content: 'Hello! How can I help you?',
    role: MessageRole.assistant,
    conversationId: 'conv-1',
    createdAt: DateTime(2024, 1, 1),
  );

  group('AiChatCubit', () {
    test('initial state is correct', () {
      expect(buildCubit().state, const AiChatState());
    });

    group('loadConversations', () {
      blocTest<AiChatCubit, AiChatState>(
        'emits [loading, loaded] when loadConversations succeeds',
        build: () {
          when(() => mockGetConversationsUseCase())
              .thenAnswer((_) async => Right([tConversation, tConversation2]));
          return buildCubit();
        },
        act: (cubit) => cubit.loadConversations(),
        expect: () => [
          const AiChatState(status: AiChatStatus.loading),
          AiChatState(
            status: AiChatStatus.loaded,
            conversations: [tConversation, tConversation2],
          ),
        ],
      );

      blocTest<AiChatCubit, AiChatState>(
        'emits [loading, error] when loadConversations fails',
        build: () {
          when(() => mockGetConversationsUseCase()).thenAnswer(
              (_) async => const Left(ServerFailure('Failed to load')));
          return buildCubit();
        },
        act: (cubit) => cubit.loadConversations(),
        expect: () => [
          const AiChatState(status: AiChatStatus.loading),
          const AiChatState(
            status: AiChatStatus.error,
            error: 'Failed to load',
          ),
        ],
      );
    });

    group('createConversation', () {
      blocTest<AiChatCubit, AiChatState>(
        'emits [loading, loaded with new conversation] when successful',
        build: () {
          when(() => mockCreateConversationUseCase(title: any(named: 'title')))
              .thenAnswer((_) async => Right(tConversation));
          when(() => mockGetSuggestedPromptsUseCase(
                  contextType: any(named: 'contextType')))
              .thenAnswer((_) async => const Right(['Hello', 'Help me']));
          return buildCubit();
        },
        act: (cubit) => cubit.createConversation(title: 'Test'),
        expect: () => [
          const AiChatState(status: AiChatStatus.loading),
          AiChatState(
            status: AiChatStatus.loaded,
            conversations: [tConversation],
            currentConversation: tConversation,
            messages: [],
          ),
          AiChatState(
            status: AiChatStatus.loaded,
            conversations: [tConversation],
            currentConversation: tConversation,
            messages: [],
            suggestedPrompts: ['Hello', 'Help me'],
          ),
        ],
      );

      blocTest<AiChatCubit, AiChatState>(
        'emits [loading, error] when createConversation fails',
        build: () {
          when(() => mockCreateConversationUseCase(title: any(named: 'title')))
              .thenAnswer(
                  (_) async => const Left(ServerFailure('Creation failed')));
          return buildCubit();
        },
        act: (cubit) => cubit.createConversation(title: 'Test'),
        expect: () => [
          const AiChatState(status: AiChatStatus.loading),
          const AiChatState(
            status: AiChatStatus.error,
            error: 'Creation failed',
          ),
        ],
      );
    });

    group('selectConversation', () {
      final conversationWithMessages = Conversation(
        id: 'conv-1',
        title: 'Test',
        messages: [tMessage],
        createdAt: DateTime(2024, 1, 1),
        updatedAt: DateTime(2024, 1, 1),
      );

      blocTest<AiChatCubit, AiChatState>(
        'emits [loading, loaded with messages] when successful',
        build: () {
          when(() => mockGetConversationUseCase(any()))
              .thenAnswer((_) async => Right(conversationWithMessages));
          when(() => mockGetSuggestedPromptsUseCase(
                  contextType: any(named: 'contextType')))
              .thenAnswer((_) async => const Right(['Help', 'Question']));
          return buildCubit();
        },
        act: (cubit) => cubit.selectConversation('conv-1'),
        expect: () => [
          const AiChatState(status: AiChatStatus.loading),
          AiChatState(
            status: AiChatStatus.loaded,
            currentConversation: conversationWithMessages,
            messages: [tMessage],
          ),
          AiChatState(
            status: AiChatStatus.loaded,
            currentConversation: conversationWithMessages,
            messages: [tMessage],
            suggestedPrompts: ['Help', 'Question'],
          ),
        ],
      );

      blocTest<AiChatCubit, AiChatState>(
        'emits [loading, error] when selectConversation fails',
        build: () {
          when(() => mockGetConversationUseCase(any())).thenAnswer(
              (_) async => const Left(NotFoundFailure('Conversation not found')));
          return buildCubit();
        },
        act: (cubit) => cubit.selectConversation('invalid-id'),
        expect: () => [
          const AiChatState(status: AiChatStatus.loading),
          const AiChatState(
            status: AiChatStatus.error,
            error: 'Conversation not found',
          ),
        ],
      );
    });

    group('sendMessage', () {
      blocTest<AiChatCubit, AiChatState>(
        'does nothing when currentConversation is null',
        build: () => buildCubit(),
        act: (cubit) => cubit.sendMessage('Hello'),
        expect: () => [],
      );

      blocTest<AiChatCubit, AiChatState>(
        'emits states correctly when sending without streaming',
        build: () {
          when(() => mockSendMessageUseCase(
                conversationId: any(named: 'conversationId'),
                message: any(named: 'message'),
                attachments: any(named: 'attachments'),
              )).thenAnswer((_) async => Right(tAssistantMessage));
          return buildCubit();
        },
        seed: () => AiChatState(
          status: AiChatStatus.loaded,
          currentConversation: tConversation,
          messages: [],
        ),
        act: (cubit) => cubit.sendMessage('Hello', useStreaming: false),
        verify: (cubit) {
          expect(cubit.state.messages.length, 2);
          expect(cubit.state.messages.last.role, MessageRole.assistant);
          expect(cubit.state.sendingStatus, SendingStatus.sent);
        },
      );
    });

    group('deleteConversation', () {
      blocTest<AiChatCubit, AiChatState>(
        'removes conversation from list when successful',
        build: () {
          when(() => mockDeleteConversationUseCase(any()))
              .thenAnswer((_) async => const Right(null));
          return buildCubit();
        },
        seed: () => AiChatState(
          status: AiChatStatus.loaded,
          conversations: [tConversation, tConversation2],
          currentConversation: tConversation,
          messages: [tMessage],
        ),
        act: (cubit) => cubit.deleteConversation('conv-1'),
        expect: () => [
          AiChatState(
            status: AiChatStatus.loaded,
            conversations: [tConversation2],
            messages: [],
          ),
        ],
      );

      blocTest<AiChatCubit, AiChatState>(
        'emits error when deletion fails',
        build: () {
          when(() => mockDeleteConversationUseCase(any())).thenAnswer(
              (_) async => const Left(ServerFailure('Delete failed')));
          return buildCubit();
        },
        seed: () => AiChatState(
          status: AiChatStatus.loaded,
          conversations: [tConversation],
        ),
        act: (cubit) => cubit.deleteConversation('conv-1'),
        expect: () => [
          AiChatState(
            status: AiChatStatus.loaded,
            conversations: [tConversation],
            error: 'Delete failed',
          ),
        ],
      );
    });

    group('updateConversationTitle', () {
      blocTest<AiChatCubit, AiChatState>(
        'updates conversation title when successful',
        build: () {
          final updated = Conversation(
            id: 'conv-1',
            title: 'New Title',
            messages: [],
            createdAt: DateTime(2024, 1, 1),
            updatedAt: DateTime(2024, 1, 1),
          );
          when(() => mockUpdateConversationUseCase(
                conversationId: any(named: 'conversationId'),
                title: any(named: 'title'),
              )).thenAnswer((_) async => Right(updated));
          return buildCubit();
        },
        seed: () => AiChatState(
          status: AiChatStatus.loaded,
          conversations: [tConversation],
          currentConversation: tConversation,
        ),
        act: (cubit) => cubit.updateConversationTitle('conv-1', 'New Title'),
        verify: (cubit) {
          expect(cubit.state.conversations.first.title, 'New Title');
        },
      );
    });

    group('clearHistory', () {
      blocTest<AiChatCubit, AiChatState>(
        'clears all conversations when successful',
        build: () {
          when(() => mockClearHistoryUseCase())
              .thenAnswer((_) async => const Right(null));
          return buildCubit();
        },
        seed: () => AiChatState(
          status: AiChatStatus.loaded,
          conversations: [tConversation, tConversation2],
          currentConversation: tConversation,
          messages: [tMessage],
        ),
        act: (cubit) => cubit.clearHistory(),
        expect: () => [
          const AiChatState(
            status: AiChatStatus.loaded,
            conversations: [],
            messages: [],
          ),
        ],
      );
    });

    group('clearCurrentConversation', () {
      blocTest<AiChatCubit, AiChatState>(
        'clears current conversation and messages',
        build: () => buildCubit(),
        seed: () => AiChatState(
          status: AiChatStatus.loaded,
          conversations: [tConversation],
          currentConversation: tConversation,
          messages: [tMessage],
        ),
        act: (cubit) => cubit.clearCurrentConversation(),
        expect: () => [
          AiChatState(
            status: AiChatStatus.loaded,
            conversations: [tConversation],
            messages: [],
          ),
        ],
      );
    });

    group('clearError', () {
      blocTest<AiChatCubit, AiChatState>(
        'clears error message',
        build: () => buildCubit(),
        seed: () => const AiChatState(
          status: AiChatStatus.loaded,
          error: 'Some error',
        ),
        act: (cubit) => cubit.clearError(),
        expect: () => [
          const AiChatState(status: AiChatStatus.loaded),
        ],
      );
    });
  });

  group('AiChatState', () {
    test('initial state has correct defaults', () {
      const state = AiChatState();
      expect(state.conversations, isEmpty);
      expect(state.currentConversation, isNull);
      expect(state.messages, isEmpty);
      expect(state.suggestedPrompts, isEmpty);
      expect(state.status, AiChatStatus.initial);
      expect(state.sendingStatus, SendingStatus.idle);
      expect(state.error, isNull);
      expect(state.streamingMessage, isNull);
    });

    test('isSending returns true when sending', () {
      const state = AiChatState(sendingStatus: SendingStatus.sending);
      expect(state.isSending, true);

      const idleState = AiChatState(sendingStatus: SendingStatus.idle);
      expect(idleState.isSending, false);
    });

    test('isStreaming returns true when streamingMessage exists', () {
      final state = AiChatState(streamingMessage: tMessage);
      expect(state.isStreaming, true);

      const noStreamState = AiChatState();
      expect(noStreamState.isStreaming, false);
    });

    test('supports value equality', () {
      final state1 = AiChatState(
        status: AiChatStatus.loaded,
        conversations: [tConversation],
      );
      final state2 = AiChatState(
        status: AiChatStatus.loaded,
        conversations: [tConversation],
      );
      expect(state1, state2);
    });

    test('copyWith clears fields correctly', () {
      final state = AiChatState(
        currentConversation: tConversation,
        streamingMessage: tMessage,
        error: 'Error',
      );

      final cleared = state.copyWith(
        clearCurrentConversation: true,
        clearStreamingMessage: true,
        clearError: true,
      );

      expect(cleared.currentConversation, isNull);
      expect(cleared.streamingMessage, isNull);
      expect(cleared.error, isNull);
    });
  });
}
