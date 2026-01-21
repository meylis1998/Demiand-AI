import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/devices/domain/entities/device.dart';
import 'package:demiand_ai/features/devices/domain/repositories/device_repository.dart';
import 'package:demiand_ai/shared/domain/usecases/usecase.dart';
import 'package:fpdart/fpdart.dart';

/// Use case to get a specific device by ID
class GetDeviceByIdUseCase implements UseCase<Device, String> {
  /// Creates a GetDeviceByIdUseCase
  GetDeviceByIdUseCase(this._repository);

  final DeviceRepository _repository;

  @override
  Future<Either<Failure, Device>> call(String deviceId) {
    return _repository.getDeviceById(deviceId);
  }
}
