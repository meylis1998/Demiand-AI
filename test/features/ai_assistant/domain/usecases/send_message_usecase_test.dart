import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/ai_assistant/domain/entities/chat_message.dart';
import 'package:demiand_ai/features/ai_assistant/domain/repositories/ai_repository.dart';
import 'package:demiand_ai/features/ai_assistant/domain/usecases/send_message_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockAiRepository extends Mock implements AiRepository {}

void main() {
  late SendMessageUseCase useCase;
  late MockAiRepository mockRepository;

  setUp(() {
    mockRepository = MockAiRepository();
    useCase = SendMessageUseCase(mockRepository);
  });

  const tConversationId = 'conv-123';
  const tMessage = 'How do I cook pasta?';

  final tResponse = ChatMessage.assistant(
    id: 'msg-1',
    content: 'Here are the steps to cook pasta...',
    conversationId: tConversationId,
  );

  group('SendMessageUseCase.call', () {
    test('should return ChatMessage when message sent successfully', () async {
      // arrange
      when(() => mockRepository.sendMessage(
            conversationId: tConversationId,
            message: tMessage,
            attachments: null,
          )).thenAnswer((_) async => Right(tResponse));

      // act
      final result = await useCase.call(
        conversationId: tConversationId,
        message: tMessage,
      );

      // assert
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not fail'),
        (response) {
          expect(response.isAssistantMessage, true);
          expect(response.content, 'Here are the steps to cook pasta...');
        },
      );
      verify(() => mockRepository.sendMessage(
            conversationId: tConversationId,
            message: tMessage,
            attachments: null,
          )).called(1);
    });

    test('should send message with attachments', () async {
      // arrange
      const attachment = MessageAttachment(
        id: 'att-1',
        type: AttachmentType.image,
        url: 'https://example.com/image.jpg',
        name: 'food.jpg',
      );
      when(() => mockRepository.sendMessage(
            conversationId: tConversationId,
            message: 'What is this dish?',
            attachments: [attachment],
          )).thenAnswer((_) async => Right(tResponse));

      // act
      final result = await useCase.call(
        conversationId: tConversationId,
        message: 'What is this dish?',
        attachments: [attachment],
      );

      // assert
      expect(result.isRight(), true);
    });

    test('should return ServerFailure when server error occurs', () async {
      // arrange
      const failure = ServerFailure('AI service unavailable');
      when(() => mockRepository.sendMessage(
            conversationId: tConversationId,
            message: tMessage,
            attachments: null,
          )).thenAnswer((_) async => const Left(failure));

      // act
      final result = await useCase.call(
        conversationId: tConversationId,
        message: tMessage,
      );

      // assert
      expect(result, const Left(failure));
    });

    test('should return NetworkFailure when no internet', () async {
      // arrange
      const failure = NetworkFailure('No internet connection');
      when(() => mockRepository.sendMessage(
            conversationId: tConversationId,
            message: tMessage,
            attachments: null,
          )).thenAnswer((_) async => const Left(failure));

      // act
      final result = await useCase.call(
        conversationId: tConversationId,
        message: tMessage,
      );

      // assert
      expect(result, const Left(failure));
    });

    test('should return NotFoundFailure when conversation not found', () async {
      // arrange
      const failure = NotFoundFailure('Conversation not found');
      when(() => mockRepository.sendMessage(
            conversationId: 'invalid-conv',
            message: tMessage,
            attachments: null,
          )).thenAnswer((_) async => const Left(failure));

      // act
      final result = await useCase.call(
        conversationId: 'invalid-conv',
        message: tMessage,
      );

      // assert
      expect(result, const Left(failure));
    });
  });

  group('SendMessageUseCase.stream', () {
    test('should stream ChatMessage responses', () async {
      // arrange
      final streamingMessage1 = ChatMessage.assistant(
        id: 'msg-1',
        content: 'Here',
        conversationId: tConversationId,
        isStreaming: true,
      );
      final streamingMessage2 = ChatMessage.assistant(
        id: 'msg-1',
        content: 'Here are the steps',
        conversationId: tConversationId,
        isStreaming: true,
      );
      final finalMessage = ChatMessage.assistant(
        id: 'msg-1',
        content: 'Here are the steps to cook pasta...',
        conversationId: tConversationId,
        isStreaming: false,
      );

      when(() => mockRepository.sendMessageStream(
            conversationId: tConversationId,
            message: tMessage,
            attachments: null,
          )).thenAnswer((_) => Stream.fromIterable([
            Right(streamingMessage1),
            Right(streamingMessage2),
            Right(finalMessage),
          ]));

      // act
      final stream = useCase.stream(
        conversationId: tConversationId,
        message: tMessage,
      );

      // assert
      final results = await stream.toList();
      expect(results.length, 3);
      expect(results[0].getOrElse((f) => throw f).isStreaming, true);
      expect(results[2].getOrElse((f) => throw f).isStreaming, false);
    });

    test('should emit failure when streaming fails', () async {
      // arrange
      const failure = ServerFailure('Stream interrupted');
      when(() => mockRepository.sendMessageStream(
            conversationId: tConversationId,
            message: tMessage,
            attachments: null,
          )).thenAnswer((_) => Stream.value(const Left(failure)));

      // act
      final stream = useCase.stream(
        conversationId: tConversationId,
        message: tMessage,
      );

      // assert
      final results = await stream.toList();
      expect(results.first, const Left(failure));
    });
  });

  group('ChatMessage', () {
    test('should create user message with factory', () {
      // act
      final message = ChatMessage.user(
        id: 'msg-1',
        content: 'Hello',
        conversationId: 'conv-1',
      );

      // assert
      expect(message.role, MessageRole.user);
      expect(message.isUserMessage, true);
      expect(message.isAssistantMessage, false);
      expect(message.content, 'Hello');
    });

    test('should create assistant message with factory', () {
      // act
      final message = ChatMessage.assistant(
        id: 'msg-1',
        content: 'Hi there!',
        conversationId: 'conv-1',
        isStreaming: true,
      );

      // assert
      expect(message.role, MessageRole.assistant);
      expect(message.isAssistantMessage, true);
      expect(message.isStreaming, true);
    });

    test('should identify system message correctly', () {
      // arrange
      final message = ChatMessage(
        id: 'msg-1',
        content: 'System info',
        role: MessageRole.system,
        createdAt: DateTime.now(),
      );

      // assert
      expect(message.isSystemMessage, true);
      expect(message.isUserMessage, false);
      expect(message.isAssistantMessage, false);
    });

    test('should copy with updated fields', () {
      // arrange
      final original = ChatMessage.user(
        id: 'msg-1',
        content: 'Original',
      );

      // act
      final updated = original.copyWith(content: 'Updated');

      // assert
      expect(updated.id, 'msg-1');
      expect(updated.content, 'Updated');
      expect(updated.role, MessageRole.user);
    });
  });

  group('MessageAttachment', () {
    test('should create image attachment', () {
      // arrange
      const attachment = MessageAttachment(
        id: 'att-1',
        type: AttachmentType.image,
        url: 'https://example.com/image.jpg',
        name: 'food.jpg',
        mimeType: 'image/jpeg',
        size: 1024,
      );

      // assert
      expect(attachment.type, AttachmentType.image);
      expect(attachment.name, 'food.jpg');
      expect(attachment.mimeType, 'image/jpeg');
      expect(attachment.size, 1024);
    });

    test('should create recipe reference attachment', () {
      // arrange
      const attachment = MessageAttachment(
        id: 'att-1',
        type: AttachmentType.recipe,
        url: '/recipes/pasta-123',
        name: 'Pasta Carbonara',
        metadata: {'recipeId': 'pasta-123'},
      );

      // assert
      expect(attachment.type, AttachmentType.recipe);
      expect(attachment.metadata['recipeId'], 'pasta-123');
    });
  });
}
