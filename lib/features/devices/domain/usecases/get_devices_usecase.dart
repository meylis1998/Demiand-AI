import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/devices/domain/entities/device.dart';
import 'package:demiand_ai/features/devices/domain/repositories/device_repository.dart';
import 'package:demiand_ai/shared/domain/usecases/usecase.dart';
import 'package:fpdart/fpdart.dart';

/// Use case to get all registered devices
class GetDevicesUseCase implements UseCase<List<Device>, NoParams> {
  /// Creates a GetDevicesUseCase
  GetDevicesUseCase(this._repository);

  final DeviceRepository _repository;

  @override
  Future<Either<Failure, List<Device>>> call(NoParams params) {
    return _repository.getDevices();
  }
}
