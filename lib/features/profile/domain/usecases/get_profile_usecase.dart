import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/auth/domain/entities/auth_user.dart';
import 'package:demiand_ai/features/profile/domain/repositories/profile_repository.dart';
import 'package:demiand_ai/shared/domain/usecases/usecase.dart';
import 'package:fpdart/fpdart.dart';

/// Use case for getting the current user profile
class GetProfileUseCase implements UseCase<AuthUser, NoParams> {
  /// Creates a GetProfileUseCase
  GetProfileUseCase(this._repository);

  final ProfileRepository _repository;

  @override
  Future<Either<Failure, AuthUser>> call(NoParams params) {
    return _repository.getProfile();
  }
}
