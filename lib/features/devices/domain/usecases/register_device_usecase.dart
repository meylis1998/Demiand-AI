import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/devices/domain/entities/device.dart';
import 'package:demiand_ai/features/devices/domain/repositories/device_repository.dart';
import 'package:demiand_ai/shared/domain/usecases/usecase.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

/// Use case to register a new device
class RegisterDeviceUseCase implements UseCase<Device, RegisterDeviceParams> {
  /// Creates a RegisterDeviceUseCase
  RegisterDeviceUseCase(this._repository);

  final DeviceRepository _repository;

  @override
  Future<Either<Failure, Device>> call(RegisterDeviceParams params) {
    return _repository.registerDevice(
      pairingCode: params.pairingCode,
      name: params.name,
    );
  }
}

/// Parameters for RegisterDeviceUseCase
class RegisterDeviceParams extends Equatable {
  /// Creates RegisterDeviceParams
  const RegisterDeviceParams({
    required this.pairingCode,
    required this.name,
  });

  /// Device pairing code
  final String pairingCode;

  /// User-defined device name
  final String name;

  @override
  List<Object?> get props => [pairingCode, name];
}
