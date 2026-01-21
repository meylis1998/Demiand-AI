import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/profile/domain/repositories/profile_repository.dart';
import 'package:demiand_ai/shared/domain/usecases/usecase.dart';
import 'package:fpdart/fpdart.dart';

/// Use case for getting user statistics
class GetUserStatsUseCase implements UseCase<UserStats, NoParams> {
  /// Creates a GetUserStatsUseCase
  GetUserStatsUseCase(this._repository);

  final ProfileRepository _repository;

  @override
  Future<Either<Failure, UserStats>> call(NoParams params) {
    return _repository.getUserStats();
  }
}
