import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/devices/domain/repositories/device_repository.dart';
import 'package:demiand_ai/shared/domain/usecases/usecase.dart';
import 'package:fpdart/fpdart.dart';

/// Use case to remove a device
class RemoveDeviceUseCase implements UseCase<void, String> {
  /// Creates a RemoveDeviceUseCase
  RemoveDeviceUseCase(this._repository);

  final DeviceRepository _repository;

  @override
  Future<Either<Failure, void>> call(String deviceId) {
    return _repository.removeDevice(deviceId);
  }
}
