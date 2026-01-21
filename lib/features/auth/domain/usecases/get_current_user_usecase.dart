import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/auth/domain/entities/auth_user.dart';
import 'package:demiand_ai/features/auth/domain/repositories/auth_repository.dart';
import 'package:demiand_ai/shared/domain/usecases/usecase.dart';
import 'package:fpdart/fpdart.dart';

/// Use case for getting the current authenticated user
class GetCurrentUserUseCase implements UseCase<AuthUser?, NoParams> {
  /// Creates a GetCurrentUserUseCase
  GetCurrentUserUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, AuthUser?>> call(NoParams params) {
    return _repository.getCurrentUser();
  }
}
