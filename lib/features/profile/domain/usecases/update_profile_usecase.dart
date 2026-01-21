import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/auth/domain/entities/auth_user.dart';
import 'package:demiand_ai/features/profile/domain/repositories/profile_repository.dart';
import 'package:demiand_ai/shared/domain/usecases/usecase.dart';
import 'package:fpdart/fpdart.dart';

/// Use case for updating the user profile
class UpdateProfileUseCase implements UseCase<AuthUser, UpdateProfileParams> {
  /// Creates an UpdateProfileUseCase
  UpdateProfileUseCase(this._repository);

  final ProfileRepository _repository;

  @override
  Future<Either<Failure, AuthUser>> call(UpdateProfileParams params) {
    return _repository.updateProfile(
      name: params.name,
      phoneNumber: params.phoneNumber,
      avatarUrl: params.avatarUrl,
    );
  }
}

/// Parameters for updating profile
class UpdateProfileParams {
  /// Creates UpdateProfileParams
  const UpdateProfileParams({
    this.name,
    this.phoneNumber,
    this.avatarUrl,
  });

  /// New name
  final String? name;

  /// New phone number
  final String? phoneNumber;

  /// New avatar URL
  final String? avatarUrl;
}
