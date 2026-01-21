import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/profile/domain/entities/user_preferences.dart';
import 'package:demiand_ai/features/profile/domain/repositories/profile_repository.dart';
import 'package:demiand_ai/shared/domain/usecases/usecase.dart';
import 'package:fpdart/fpdart.dart';

/// Use case for getting user preferences
class GetPreferencesUseCase implements UseCase<UserPreferences, NoParams> {
  /// Creates a GetPreferencesUseCase
  GetPreferencesUseCase(this._repository);

  final ProfileRepository _repository;

  @override
  Future<Either<Failure, UserPreferences>> call(NoParams params) {
    return _repository.getPreferences();
  }
}
