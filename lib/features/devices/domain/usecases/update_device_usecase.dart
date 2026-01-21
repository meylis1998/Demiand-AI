import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/devices/domain/entities/device.dart';
import 'package:demiand_ai/features/devices/domain/repositories/device_repository.dart';
import 'package:demiand_ai/shared/domain/usecases/usecase.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

/// Use case to update device settings
class UpdateDeviceUseCase implements UseCase<Device, UpdateDeviceParams> {
  /// Creates an UpdateDeviceUseCase
  UpdateDeviceUseCase(this._repository);

  final DeviceRepository _repository;

  @override
  Future<Either<Failure, Device>> call(UpdateDeviceParams params) {
    return _repository.updateDevice(
      deviceId: params.deviceId,
      name: params.name,
      settings: params.settings,
    );
  }
}

/// Parameters for UpdateDeviceUseCase
class UpdateDeviceParams extends Equatable {
  /// Creates UpdateDeviceParams
  const UpdateDeviceParams({
    required this.deviceId,
    this.name,
    this.settings,
  });

  /// Device ID
  final String deviceId;

  /// New device name
  final String? name;

  /// New settings
  final Map<String, dynamic>? settings;

  @override
  List<Object?> get props => [deviceId, name, settings];
}
