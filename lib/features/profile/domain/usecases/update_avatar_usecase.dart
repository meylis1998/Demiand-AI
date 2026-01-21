import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/profile/domain/repositories/profile_repository.dart';
import 'package:demiand_ai/shared/domain/usecases/usecase.dart';
import 'package:fpdart/fpdart.dart';

/// Use case for updating the user's avatar
class UpdateAvatarUseCase implements UseCase<String, String> {
  /// Creates an UpdateAvatarUseCase
  UpdateAvatarUseCase(this._repository);

  final ProfileRepository _repository;

  @override
  Future<Either<Failure, String>> call(String imagePath) {
    return _repository.updateAvatar(imagePath);
  }
}

/// Use case for deleting the user's avatar
class DeleteAvatarUseCase implements UseCase<void, NoParams> {
  /// Creates a DeleteAvatarUseCase
  DeleteAvatarUseCase(this._repository);

  final ProfileRepository _repository;

  @override
  Future<Either<Failure, void>> call(NoParams params) {
    return _repository.deleteAvatar();
  }
}
