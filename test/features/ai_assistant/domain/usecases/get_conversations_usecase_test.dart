import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/ai_assistant/domain/entities/conversation.dart';
import 'package:demiand_ai/features/ai_assistant/domain/repositories/ai_repository.dart';
import 'package:demiand_ai/features/ai_assistant/domain/usecases/get_conversations_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockAiRepository extends Mock implements AiRepository {}

void main() {
  late GetConversationsUseCase getConversationsUseCase;
  late GetConversationUseCase getConversationUseCase;
  late MockAiRepository mockRepository;

  setUp(() {
    mockRepository = MockAiRepository();
    getConversationsUseCase = GetConversationsUseCase(mockRepository);
    getConversationUseCase = GetConversationUseCase(mockRepository);
  });

  final tConversations = [
    Conversation(
      id: 'conv-1',
      title: 'Recipe Help',
      createdAt: DateTime(2024, 1, 1),
      context: const ConversationContext(type: ContextType.recipe),
    ),
    Conversation(
      id: 'conv-2',
      title: 'Cooking Tips',
      createdAt: DateTime(2024, 1, 2),
      context: const ConversationContext(type: ContextType.cooking),
    ),
  ];

  group('GetConversationsUseCase', () {
    test('should return list of conversations when successful', () async {
      // arrange
      when(() => mockRepository.getConversations())
          .thenAnswer((_) async => Right(tConversations));

      // act
      final result = await getConversationsUseCase();

      // assert
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not fail'),
        (conversations) {
          expect(conversations.length, 2);
          expect(conversations[0].title, 'Recipe Help');
          expect(conversations[1].title, 'Cooking Tips');
        },
      );
      verify(() => mockRepository.getConversations()).called(1);
    });

    test('should return empty list when no conversations exist', () async {
      // arrange
      when(() => mockRepository.getConversations())
          .thenAnswer((_) async => const Right([]));

      // act
      final result = await getConversationsUseCase();

      // assert
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not fail'),
        (conversations) => expect(conversations, isEmpty),
      );
    });

    test('should return ServerFailure when server error occurs', () async {
      // arrange
      const failure = ServerFailure('Failed to load conversations');
      when(() => mockRepository.getConversations())
          .thenAnswer((_) async => const Left(failure));

      // act
      final result = await getConversationsUseCase();

      // assert
      expect(result, const Left(failure));
    });

    test('should return CacheFailure when cache error occurs', () async {
      // arrange
      const failure = CacheFailure('Cache error');
      when(() => mockRepository.getConversations())
          .thenAnswer((_) async => const Left(failure));

      // act
      final result = await getConversationsUseCase();

      // assert
      expect(result, const Left(failure));
    });
  });

  group('GetConversationUseCase', () {
    final tConversation = Conversation(
      id: 'conv-1',
      title: 'Recipe Help',
      createdAt: DateTime(2024, 1, 1),
      context: const ConversationContext(
        type: ContextType.recipe,
        recipeId: 'recipe-123',
      ),
    );

    test('should return conversation when found', () async {
      // arrange
      when(() => mockRepository.getConversation('conv-1'))
          .thenAnswer((_) async => Right(tConversation));

      // act
      final result = await getConversationUseCase('conv-1');

      // assert
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not fail'),
        (conversation) {
          expect(conversation.id, 'conv-1');
          expect(conversation.title, 'Recipe Help');
          expect(conversation.context?.recipeId, 'recipe-123');
        },
      );
    });

    test('should return NotFoundFailure when conversation not found', () async {
      // arrange
      const failure = NotFoundFailure('Conversation not found');
      when(() => mockRepository.getConversation('invalid-id'))
          .thenAnswer((_) async => const Left(failure));

      // act
      final result = await getConversationUseCase('invalid-id');

      // assert
      expect(result, const Left(failure));
    });
  });

  group('Conversation', () {
    test('should create with factory constructor', () {
      // act
      final conversation = Conversation.create(
        id: 'new-conv',
        title: 'Test Conversation',
        context: const ConversationContext(type: ContextType.general),
      );

      // assert
      expect(conversation.id, 'new-conv');
      expect(conversation.title, 'Test Conversation');
      expect(conversation.context?.type, ContextType.general);
      expect(conversation.isEmpty, true);
    });

    test('should use default title when not provided', () {
      // act
      final conversation = Conversation.create(id: 'new-conv');

      // assert
      expect(conversation.title, 'New Conversation');
    });

    test('should calculate message count correctly', () {
      // arrange
      final conversation = Conversation(
        id: 'conv-1',
        title: 'Test',
        createdAt: DateTime(2024, 1, 1),
        messages: const [],
      );

      // assert
      expect(conversation.messageCount, 0);
      expect(conversation.isEmpty, true);
      expect(conversation.lastMessage, isNull);
    });

    test('should copy with updated fields', () {
      // arrange
      final original = Conversation(
        id: 'conv-1',
        title: 'Original',
        createdAt: DateTime(2024, 1, 1),
      );

      // act
      final updated = original.copyWith(title: 'Updated');

      // assert
      expect(updated.id, 'conv-1');
      expect(updated.title, 'Updated');
    });
  });

  group('ConversationContext', () {
    test('should create recipe context', () {
      // act
      final context = ConversationContext.recipe('recipe-123');

      // assert
      expect(context.type, ContextType.recipe);
      expect(context.recipeId, 'recipe-123');
      expect(context.deviceId, isNull);
    });

    test('should create device context', () {
      // act
      final context = ConversationContext.device('device-123');

      // assert
      expect(context.type, ContextType.device);
      expect(context.deviceId, 'device-123');
      expect(context.recipeId, isNull);
    });

    test('should create cooking context', () {
      // act
      final context = ConversationContext.cooking();

      // assert
      expect(context.type, ContextType.cooking);
    });
  });
}
