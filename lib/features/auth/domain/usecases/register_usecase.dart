import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/auth/domain/entities/auth_token.dart';
import 'package:demiand_ai/features/auth/domain/entities/auth_user.dart';
import 'package:demiand_ai/features/auth/domain/repositories/auth_repository.dart';
import 'package:demiand_ai/shared/domain/usecases/usecase.dart';
import 'package:fpdart/fpdart.dart';

/// Use case for user registration
class RegisterUseCase implements UseCase<AuthUser, RegistrationData> {
  /// Creates a RegisterUseCase
  RegisterUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, AuthUser>> call(RegistrationData params) {
    return _repository.register(params);
  }
}
