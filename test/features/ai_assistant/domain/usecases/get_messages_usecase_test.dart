import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/ai_assistant/domain/entities/chat_message.dart';
import 'package:demiand_ai/features/ai_assistant/domain/repositories/ai_repository.dart';
import 'package:demiand_ai/features/ai_assistant/domain/usecases/get_messages_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockAiRepository extends Mock implements AiRepository {}

void main() {
  late GetMessagesUseCase useCase;
  late MockAiRepository mockRepository;

  setUp(() {
    mockRepository = MockAiRepository();
    useCase = GetMessagesUseCase(mockRepository);
  });

  const tConversationId = 'conv-123';
  final tMessages = [
    ChatMessage.user(
      id: 'msg-1',
      content: 'How do I cook pasta?',
      conversationId: tConversationId,
    ),
    ChatMessage.assistant(
      id: 'msg-2',
      content: 'Here are the steps to cook pasta...',
      conversationId: tConversationId,
    ),
  ];

  group('GetMessagesUseCase', () {
    test('should return list of messages when successful', () async {
      // arrange
      when(() => mockRepository.getMessages(
            conversationId: tConversationId,
            limit: 50,
            offset: 0,
          )).thenAnswer((_) async => Right(tMessages));

      // act
      final result = await useCase(conversationId: tConversationId);

      // assert
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not fail'),
        (messages) {
          expect(messages.length, 2);
          expect(messages[0].isUserMessage, true);
          expect(messages[1].isAssistantMessage, true);
        },
      );
    });

    test('should return empty list when no messages', () async {
      // arrange
      when(() => mockRepository.getMessages(
            conversationId: tConversationId,
            limit: 50,
            offset: 0,
          )).thenAnswer((_) async => const Right([]));

      // act
      final result = await useCase(conversationId: tConversationId);

      // assert
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not fail'),
        (messages) => expect(messages, isEmpty),
      );
    });

    test('should respect limit parameter', () async {
      // arrange
      when(() => mockRepository.getMessages(
            conversationId: tConversationId,
            limit: 10,
            offset: 0,
          )).thenAnswer((_) async => Right(tMessages));

      // act
      final result = await useCase(
        conversationId: tConversationId,
        limit: 10,
      );

      // assert
      expect(result.isRight(), true);
      verify(() => mockRepository.getMessages(
            conversationId: tConversationId,
            limit: 10,
            offset: 0,
          )).called(1);
    });

    test('should respect offset parameter', () async {
      // arrange
      when(() => mockRepository.getMessages(
            conversationId: tConversationId,
            limit: 50,
            offset: 20,
          )).thenAnswer((_) async => Right(tMessages));

      // act
      final result = await useCase(
        conversationId: tConversationId,
        offset: 20,
      );

      // assert
      expect(result.isRight(), true);
      verify(() => mockRepository.getMessages(
            conversationId: tConversationId,
            limit: 50,
            offset: 20,
          )).called(1);
    });

    test('should return NotFoundFailure when conversation not found', () async {
      // arrange
      const failure = NotFoundFailure('Conversation not found');
      when(() => mockRepository.getMessages(
            conversationId: 'invalid-id',
            limit: 50,
            offset: 0,
          )).thenAnswer((_) async => const Left(failure));

      // act
      final result = await useCase(conversationId: 'invalid-id');

      // assert
      expect(result, const Left(failure));
    });

    test('should return ServerFailure when server error occurs', () async {
      // arrange
      const failure = ServerFailure('Failed to load messages');
      when(() => mockRepository.getMessages(
            conversationId: tConversationId,
            limit: 50,
            offset: 0,
          )).thenAnswer((_) async => const Left(failure));

      // act
      final result = await useCase(conversationId: tConversationId);

      // assert
      expect(result, const Left(failure));
    });
  });
}
