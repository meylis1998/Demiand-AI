import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/devices/domain/entities/device.dart';
import 'package:demiand_ai/features/devices/domain/entities/device_command.dart';
import 'package:demiand_ai/features/devices/domain/repositories/device_repository.dart';
import 'package:demiand_ai/shared/domain/usecases/usecase.dart';
import 'package:fpdart/fpdart.dart';

/// Use case to get presets for a device type
class GetPresetsUseCase implements UseCase<List<DevicePreset>, DeviceType> {
  /// Creates a GetPresetsUseCase
  GetPresetsUseCase(this._repository);

  final DeviceRepository _repository;

  @override
  Future<Either<Failure, List<DevicePreset>>> call(DeviceType deviceType) {
    return _repository.getPresets(deviceType);
  }
}
