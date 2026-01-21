import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/devices/domain/repositories/device_repository.dart';
import 'package:demiand_ai/shared/domain/usecases/usecase.dart';
import 'package:fpdart/fpdart.dart';

/// Use case to scan for available devices to pair
class ScanDevicesUseCase
    implements UseCase<List<DiscoveredDevice>, NoParams> {
  /// Creates a ScanDevicesUseCase
  ScanDevicesUseCase(this._repository);

  final DeviceRepository _repository;

  @override
  Future<Either<Failure, List<DiscoveredDevice>>> call(NoParams params) {
    return _repository.scanForDevices();
  }
}
