import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/ai_assistant/domain/entities/conversation.dart';
import 'package:demiand_ai/features/ai_assistant/domain/repositories/ai_repository.dart';
import 'package:demiand_ai/features/ai_assistant/domain/usecases/manage_conversation_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockAiRepository extends Mock implements AiRepository {}

void main() {
  late CreateConversationUseCase createUseCase;
  late UpdateConversationUseCase updateUseCase;
  late DeleteConversationUseCase deleteUseCase;
  late ClearHistoryUseCase clearHistoryUseCase;
  late MockAiRepository mockRepository;

  setUp(() {
    mockRepository = MockAiRepository();
    createUseCase = CreateConversationUseCase(mockRepository);
    updateUseCase = UpdateConversationUseCase(mockRepository);
    deleteUseCase = DeleteConversationUseCase(mockRepository);
    clearHistoryUseCase = ClearHistoryUseCase(mockRepository);
  });

  group('CreateConversationUseCase', () {
    final tConversation = Conversation(
      id: 'conv-1',
      title: 'New Conversation',
      createdAt: DateTime(2024, 1, 1),
    );

    test('should create conversation with default title', () async {
      // arrange
      when(() => mockRepository.createConversation(
            title: null,
            context: null,
          )).thenAnswer((_) async => Right(tConversation));

      // act
      final result = await createUseCase();

      // assert
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not fail'),
        (conversation) => expect(conversation.title, 'New Conversation'),
      );
    });

    test('should create conversation with custom title', () async {
      // arrange
      final customConversation = Conversation(
        id: 'conv-1',
        title: 'Recipe Help',
        createdAt: DateTime(2024, 1, 1),
      );
      when(() => mockRepository.createConversation(
            title: 'Recipe Help',
            context: null,
          )).thenAnswer((_) async => Right(customConversation));

      // act
      final result = await createUseCase(title: 'Recipe Help');

      // assert
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not fail'),
        (conversation) => expect(conversation.title, 'Recipe Help'),
      );
    });

    test('should create conversation with context', () async {
      // arrange
      const context = ConversationContext(
        type: ContextType.recipe,
        recipeId: 'recipe-123',
      );
      final contextConversation = Conversation(
        id: 'conv-1',
        title: 'Recipe Help',
        createdAt: DateTime(2024, 1, 1),
        context: context,
      );
      when(() => mockRepository.createConversation(
            title: 'Recipe Help',
            context: context,
          )).thenAnswer((_) async => Right(contextConversation));

      // act
      final result = await createUseCase(
        title: 'Recipe Help',
        context: context,
      );

      // assert
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not fail'),
        (conversation) {
          expect(conversation.context?.type, ContextType.recipe);
          expect(conversation.context?.recipeId, 'recipe-123');
        },
      );
    });

    test('should return ServerFailure when creation fails', () async {
      // arrange
      const failure = ServerFailure('Failed to create conversation');
      when(() => mockRepository.createConversation(
            title: null,
            context: null,
          )).thenAnswer((_) async => const Left(failure));

      // act
      final result = await createUseCase();

      // assert
      expect(result, const Left(failure));
    });
  });

  group('UpdateConversationUseCase', () {
    final tConversation = Conversation(
      id: 'conv-1',
      title: 'Updated Title',
      createdAt: DateTime(2024, 1, 1),
      updatedAt: DateTime(2024, 1, 2),
    );

    test('should update conversation title', () async {
      // arrange
      when(() => mockRepository.updateConversation(
            conversationId: 'conv-1',
            title: 'Updated Title',
            context: null,
          )).thenAnswer((_) async => Right(tConversation));

      // act
      final result = await updateUseCase(
        conversationId: 'conv-1',
        title: 'Updated Title',
      );

      // assert
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not fail'),
        (conversation) => expect(conversation.title, 'Updated Title'),
      );
    });

    test('should update conversation context', () async {
      // arrange
      const newContext = ConversationContext(
        type: ContextType.device,
        deviceId: 'device-123',
      );
      final updatedConversation = Conversation(
        id: 'conv-1',
        title: 'Device Help',
        createdAt: DateTime(2024, 1, 1),
        context: newContext,
      );
      when(() => mockRepository.updateConversation(
            conversationId: 'conv-1',
            title: null,
            context: newContext,
          )).thenAnswer((_) async => Right(updatedConversation));

      // act
      final result = await updateUseCase(
        conversationId: 'conv-1',
        context: newContext,
      );

      // assert
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not fail'),
        (conversation) {
          expect(conversation.context?.type, ContextType.device);
          expect(conversation.context?.deviceId, 'device-123');
        },
      );
    });

    test('should return NotFoundFailure when conversation not found', () async {
      // arrange
      const failure = NotFoundFailure('Conversation not found');
      when(() => mockRepository.updateConversation(
            conversationId: 'invalid-id',
            title: 'Test',
            context: null,
          )).thenAnswer((_) async => const Left(failure));

      // act
      final result = await updateUseCase(
        conversationId: 'invalid-id',
        title: 'Test',
      );

      // assert
      expect(result, const Left(failure));
    });
  });

  group('DeleteConversationUseCase', () {
    test('should delete conversation successfully', () async {
      // arrange
      when(() => mockRepository.deleteConversation('conv-1'))
          .thenAnswer((_) async => const Right(null));

      // act
      final result = await deleteUseCase('conv-1');

      // assert
      expect(result.isRight(), true);
      verify(() => mockRepository.deleteConversation('conv-1')).called(1);
    });

    test('should return NotFoundFailure when conversation not found', () async {
      // arrange
      const failure = NotFoundFailure('Conversation not found');
      when(() => mockRepository.deleteConversation('invalid-id'))
          .thenAnswer((_) async => const Left(failure));

      // act
      final result = await deleteUseCase('invalid-id');

      // assert
      expect(result, const Left(failure));
    });

    test('should return ServerFailure when deletion fails', () async {
      // arrange
      const failure = ServerFailure('Failed to delete conversation');
      when(() => mockRepository.deleteConversation('conv-1'))
          .thenAnswer((_) async => const Left(failure));

      // act
      final result = await deleteUseCase('conv-1');

      // assert
      expect(result, const Left(failure));
    });
  });

  group('ClearHistoryUseCase', () {
    test('should clear all history successfully', () async {
      // arrange
      when(() => mockRepository.clearHistory())
          .thenAnswer((_) async => const Right(null));

      // act
      final result = await clearHistoryUseCase();

      // assert
      expect(result.isRight(), true);
      verify(() => mockRepository.clearHistory()).called(1);
    });

    test('should return ServerFailure when clearing fails', () async {
      // arrange
      const failure = ServerFailure('Failed to clear history');
      when(() => mockRepository.clearHistory())
          .thenAnswer((_) async => const Left(failure));

      // act
      final result = await clearHistoryUseCase();

      // assert
      expect(result, const Left(failure));
    });
  });
}
