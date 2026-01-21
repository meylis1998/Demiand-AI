import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/devices/domain/entities/device_event.dart';
import 'package:demiand_ai/features/devices/domain/repositories/device_repository.dart';
import 'package:demiand_ai/shared/domain/usecases/usecase.dart';
import 'package:fpdart/fpdart.dart';

/// Use case to get device usage statistics
class GetUsageStatsUseCase implements UseCase<DeviceUsageStats, String> {
  /// Creates a GetUsageStatsUseCase
  GetUsageStatsUseCase(this._repository);

  final DeviceRepository _repository;

  @override
  Future<Either<Failure, DeviceUsageStats>> call(String deviceId) {
    return _repository.getUsageStats(deviceId);
  }
}
