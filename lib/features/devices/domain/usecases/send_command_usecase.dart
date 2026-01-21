import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/devices/domain/entities/device_command.dart';
import 'package:demiand_ai/features/devices/domain/repositories/device_repository.dart';
import 'package:demiand_ai/shared/domain/usecases/usecase.dart';
import 'package:fpdart/fpdart.dart';

/// Use case to send a command to a device
class SendCommandUseCase implements UseCase<DeviceCommandResult, DeviceCommand> {
  /// Creates a SendCommandUseCase
  SendCommandUseCase(this._repository);

  final DeviceRepository _repository;

  @override
  Future<Either<Failure, DeviceCommandResult>> call(DeviceCommand command) {
    return _repository.sendCommand(command);
  }
}
