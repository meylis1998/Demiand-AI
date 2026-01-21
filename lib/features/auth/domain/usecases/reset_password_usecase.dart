import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/auth/domain/repositories/auth_repository.dart';
import 'package:demiand_ai/shared/domain/usecases/usecase.dart';
import 'package:fpdart/fpdart.dart';

/// Use case for sending password reset email
class SendPasswordResetEmailUseCase implements UseCase<void, String> {
  /// Creates a SendPasswordResetEmailUseCase
  SendPasswordResetEmailUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, void>> call(String email) {
    return _repository.sendPasswordResetEmail(email);
  }
}
