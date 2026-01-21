import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/profile/domain/repositories/profile_repository.dart';
import 'package:demiand_ai/shared/domain/usecases/usecase.dart';
import 'package:fpdart/fpdart.dart';

/// Use case for changing the user's password
class ChangePasswordUseCase implements UseCase<void, ChangePasswordParams> {
  /// Creates a ChangePasswordUseCase
  ChangePasswordUseCase(this._repository);

  final ProfileRepository _repository;

  @override
  Future<Either<Failure, void>> call(ChangePasswordParams params) {
    return _repository.changePassword(
      currentPassword: params.currentPassword,
      newPassword: params.newPassword,
    );
  }
}

/// Parameters for changing password
class ChangePasswordParams {
  /// Creates ChangePasswordParams
  const ChangePasswordParams({
    required this.currentPassword,
    required this.newPassword,
  });

  /// Current password
  final String currentPassword;

  /// New password
  final String newPassword;
}
