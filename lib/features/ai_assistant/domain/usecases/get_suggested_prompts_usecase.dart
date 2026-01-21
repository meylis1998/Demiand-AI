import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/ai_assistant/domain/entities/conversation.dart';
import 'package:demiand_ai/features/ai_assistant/domain/repositories/ai_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Use case for getting suggested prompts
class GetSuggestedPromptsUseCase {
  /// Creates a GetSuggestedPromptsUseCase
  const GetSuggestedPromptsUseCase(this._repository);

  final AiRepository _repository;

  /// Gets suggested prompts based on context
  Future<Either<Failure, List<String>>> call({
    ContextType? contextType,
    String? recipeId,
    String? deviceId,
  }) {
    return _repository.getSuggestedPrompts(
      contextType: contextType,
      recipeId: recipeId,
      deviceId: deviceId,
    );
  }
}
