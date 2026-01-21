import 'package:demiand_ai/features/auth/domain/repositories/auth_repository.dart';

/// Use case for checking authentication status
class CheckAuthStatusUseCase {
  /// Creates a CheckAuthStatusUseCase
  CheckAuthStatusUseCase(this._repository);

  final AuthRepository _repository;

  /// Checks if the user is authenticated
  Future<bool> call() {
    return _repository.isAuthenticated();
  }
}
