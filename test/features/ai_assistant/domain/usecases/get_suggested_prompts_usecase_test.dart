import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/ai_assistant/domain/entities/conversation.dart';
import 'package:demiand_ai/features/ai_assistant/domain/repositories/ai_repository.dart';
import 'package:demiand_ai/features/ai_assistant/domain/usecases/get_suggested_prompts_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockAiRepository extends Mock implements AiRepository {}

void main() {
  late GetSuggestedPromptsUseCase useCase;
  late MockAiRepository mockRepository;

  setUp(() {
    mockRepository = MockAiRepository();
    useCase = GetSuggestedPromptsUseCase(mockRepository);
  });

  group('GetSuggestedPromptsUseCase', () {
    const tGeneralPrompts = [
      'What can I cook today?',
      'Give me a quick dinner idea',
      'How do I meal prep?',
    ];

    const tRecipePrompts = [
      'How do I make this recipe?',
      'Can I substitute an ingredient?',
      'What wine pairs well with this?',
    ];

    const tDevicePrompts = [
      'What temperature should I use?',
      'How long should I cook this?',
      'What mode is best for baking?',
    ];

    test('should return general prompts when no context provided', () async {
      // arrange
      when(() => mockRepository.getSuggestedPrompts(
            contextType: null,
            recipeId: null,
            deviceId: null,
          )).thenAnswer((_) async => const Right(tGeneralPrompts));

      // act
      final result = await useCase();

      // assert
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not fail'),
        (prompts) {
          expect(prompts.length, 3);
          expect(prompts, contains('What can I cook today?'));
        },
      );
    });

    test('should return recipe-specific prompts when recipe context', () async {
      // arrange
      when(() => mockRepository.getSuggestedPrompts(
            contextType: ContextType.recipe,
            recipeId: 'recipe-123',
            deviceId: null,
          )).thenAnswer((_) async => const Right(tRecipePrompts));

      // act
      final result = await useCase(
        contextType: ContextType.recipe,
        recipeId: 'recipe-123',
      );

      // assert
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not fail'),
        (prompts) {
          expect(prompts, contains('How do I make this recipe?'));
        },
      );
    });

    test('should return device-specific prompts when device context', () async {
      // arrange
      when(() => mockRepository.getSuggestedPrompts(
            contextType: ContextType.device,
            recipeId: null,
            deviceId: 'device-123',
          )).thenAnswer((_) async => const Right(tDevicePrompts));

      // act
      final result = await useCase(
        contextType: ContextType.device,
        deviceId: 'device-123',
      );

      // assert
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not fail'),
        (prompts) {
          expect(prompts, contains('What temperature should I use?'));
        },
      );
    });

    test('should return cooking prompts for cooking context', () async {
      // arrange
      const cookingPrompts = [
        'How do I know when it\'s done?',
        'What\'s the right internal temperature?',
      ];
      when(() => mockRepository.getSuggestedPrompts(
            contextType: ContextType.cooking,
            recipeId: null,
            deviceId: null,
          )).thenAnswer((_) async => const Right(cookingPrompts));

      // act
      final result = await useCase(contextType: ContextType.cooking);

      // assert
      expect(result.isRight(), true);
    });

    test('should return meal planning prompts for mealPlanning context',
        () async {
      // arrange
      const mealPlanPrompts = [
        'Plan my weekly meals',
        'Create a shopping list',
      ];
      when(() => mockRepository.getSuggestedPrompts(
            contextType: ContextType.mealPlanning,
            recipeId: null,
            deviceId: null,
          )).thenAnswer((_) async => const Right(mealPlanPrompts));

      // act
      final result = await useCase(contextType: ContextType.mealPlanning);

      // assert
      expect(result.isRight(), true);
    });

    test('should return empty list when no suggestions available', () async {
      // arrange
      when(() => mockRepository.getSuggestedPrompts(
            contextType: null,
            recipeId: null,
            deviceId: null,
          )).thenAnswer((_) async => const Right([]));

      // act
      final result = await useCase();

      // assert
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not fail'),
        (prompts) => expect(prompts, isEmpty),
      );
    });

    test('should return ServerFailure when server error occurs', () async {
      // arrange
      const failure = ServerFailure('Failed to get suggestions');
      when(() => mockRepository.getSuggestedPrompts(
            contextType: null,
            recipeId: null,
            deviceId: null,
          )).thenAnswer((_) async => const Left(failure));

      // act
      final result = await useCase();

      // assert
      expect(result, const Left(failure));
    });

    test('should return NetworkFailure when no internet', () async {
      // arrange
      const failure = NetworkFailure('No internet connection');
      when(() => mockRepository.getSuggestedPrompts(
            contextType: null,
            recipeId: null,
            deviceId: null,
          )).thenAnswer((_) async => const Left(failure));

      // act
      final result = await useCase();

      // assert
      expect(result, const Left(failure));
    });
  });
}
