import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/profile/domain/entities/user_preferences.dart';
import 'package:demiand_ai/features/profile/domain/repositories/profile_repository.dart';
import 'package:demiand_ai/shared/domain/usecases/usecase.dart';
import 'package:fpdart/fpdart.dart';

/// Use case for updating user preferences
class UpdatePreferencesUseCase
    implements UseCase<UserPreferences, UserPreferences> {
  /// Creates an UpdatePreferencesUseCase
  UpdatePreferencesUseCase(this._repository);

  final ProfileRepository _repository;

  @override
  Future<Either<Failure, UserPreferences>> call(UserPreferences params) {
    return _repository.updatePreferences(params);
  }
}
