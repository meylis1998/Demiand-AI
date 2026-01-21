import 'dart:async';

import 'package:demiand_ai/core/error/exceptions.dart';
import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/core/network/network_info.dart';
import 'package:demiand_ai/core/network/websocket_manager.dart';
import 'package:demiand_ai/features/devices/data/datasources/device_local_datasource.dart';
import 'package:demiand_ai/features/devices/data/datasources/device_remote_datasource.dart';
import 'package:demiand_ai/features/devices/data/models/device_model.dart';
import 'package:demiand_ai/features/devices/domain/entities/device.dart';
import 'package:demiand_ai/features/devices/domain/entities/device_command.dart';
import 'package:demiand_ai/features/devices/domain/entities/device_event.dart';
import 'package:demiand_ai/features/devices/domain/repositories/device_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Implementation of DeviceRepository
class DeviceRepositoryImpl implements DeviceRepository {
  /// Creates a DeviceRepositoryImpl
  DeviceRepositoryImpl({
    required DeviceRemoteDataSource remoteDataSource,
    required DeviceLocalDataSource localDataSource,
    required NetworkInfo networkInfo,
    required WebSocketManager webSocketManager,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource,
        _networkInfo = networkInfo,
        _webSocketManager = webSocketManager;

  final DeviceRemoteDataSource _remoteDataSource;
  final DeviceLocalDataSource _localDataSource;
  final NetworkInfo _networkInfo;
  final WebSocketManager _webSocketManager;

  final Map<String, StreamController<DeviceEvent>> _eventControllers = {};
  StreamController<DeviceEvent>? _allEventsController;

  @override
  Future<Either<Failure, List<Device>>> getDevices() async {
    if (await _networkInfo.isConnected) {
      try {
        final devices = await _remoteDataSource.getDevices();
        await _localDataSource.cacheDevices(devices);
        return Right(devices);
      } on ServerException catch (e) {
        // Try to get from cache on server error
        final cachedDevices = await _localDataSource.getCachedDevices();
        if (cachedDevices.isNotEmpty) {
          return Right(cachedDevices);
        }
        return Left(ServerFailure(e.message));
      }
    } else {
      final cachedDevices = await _localDataSource.getCachedDevices();
      if (cachedDevices.isNotEmpty) {
        return Right(cachedDevices);
      }
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, Device>> getDeviceById(String deviceId) async {
    if (await _networkInfo.isConnected) {
      try {
        final device = await _remoteDataSource.getDeviceById(deviceId);
        await _localDataSource.cacheDevice(device);
        return Right(device);
      } on ServerException catch (e) {
        final cachedDevice = await _localDataSource.getCachedDevice(deviceId);
        if (cachedDevice != null) {
          return Right(cachedDevice);
        }
        return Left(ServerFailure(e.message));
      }
    } else {
      final cachedDevice = await _localDataSource.getCachedDevice(deviceId);
      if (cachedDevice != null) {
        return Right(cachedDevice);
      }
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, Device>> registerDevice({
    required String pairingCode,
    required String name,
  }) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure('No internet connection'));
    }

    try {
      final device = await _remoteDataSource.registerDevice(
        pairingCode: pairingCode,
        name: name,
      );
      await _localDataSource.cacheDevice(device);
      return Right(device);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, void>> removeDevice(String deviceId) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure('No internet connection'));
    }

    try {
      await _remoteDataSource.removeDevice(deviceId);
      await _localDataSource.removeDevice(deviceId);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Device>> updateDevice({
    required String deviceId,
    String? name,
    Map<String, dynamic>? settings,
  }) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure('No internet connection'));
    }

    try {
      final device = await _remoteDataSource.updateDevice(
        deviceId: deviceId,
        name: name,
        settings: settings,
      );
      await _localDataSource.cacheDevice(device);
      return Right(device);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, DeviceCommandResult>> sendCommand(
    DeviceCommand command,
  ) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure('No internet connection'));
    }

    try {
      final result = await _remoteDataSource.sendCommand(command);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, List<DevicePreset>>> getPresets(
    DeviceType deviceType,
  ) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure('No internet connection'));
    }

    try {
      final presets = await _remoteDataSource.getPresets(deviceType);
      return Right(presets);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, DeviceUsageStats>> getUsageStats(
    String deviceId,
  ) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure('No internet connection'));
    }

    try {
      final stats = await _remoteDataSource.getUsageStats(deviceId);
      return Right(stats);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, void>> startFirmwareUpdate(String deviceId) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure('No internet connection'));
    }

    try {
      await _remoteDataSource.startFirmwareUpdate(deviceId);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Stream<DeviceEvent> subscribeToDeviceEvents(String deviceId) {
    if (!_eventControllers.containsKey(deviceId)) {
      _eventControllers[deviceId] = StreamController<DeviceEvent>.broadcast();
      _connectToDeviceWebSocket(deviceId);
    }
    return _eventControllers[deviceId]!.stream;
  }

  @override
  Stream<DeviceEvent> subscribeToAllEvents() {
    _allEventsController ??= StreamController<DeviceEvent>.broadcast();
    _connectToAllDevicesWebSocket();
    return _allEventsController!.stream;
  }

  @override
  Future<void> unsubscribeFromDevice(String deviceId) async {
    final controller = _eventControllers.remove(deviceId);
    await controller?.close();
    await _webSocketManager.disconnect();
  }

  @override
  Future<Either<Failure, List<DeviceEvent>>> getEventHistory({
    required String deviceId,
    DateTime? startDate,
    DateTime? endDate,
    int limit = 50,
  }) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure('No internet connection'));
    }

    try {
      final events = await _remoteDataSource.getEventHistory(
        deviceId: deviceId,
        startDate: startDate,
        endDate: endDate,
        limit: limit,
      );
      return Right(events);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, bool>> pingDevice(String deviceId) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure('No internet connection'));
    }

    try {
      final reachable = await _remoteDataSource.pingDevice(deviceId);
      return Right(reachable);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, List<DiscoveredDevice>>> scanForDevices() async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure('No internet connection'));
    }

    try {
      final devices = await _remoteDataSource.scanForDevices();
      return Right(devices);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  void _connectToDeviceWebSocket(String deviceId) {
    _webSocketManager.connect(path: '/devices/$deviceId/events');
    _webSocketManager.messageStream.listen((data) {
      try {
        final event = DeviceEvent.fromJson(data as Map<String, dynamic>);
        _eventControllers[deviceId]?.add(event);
        _allEventsController?.add(event);

        // Update local cache with new state if applicable
        if (event.type == DeviceEventType.stateChanged) {
          _localDataSource.updateDeviceState(
            deviceId,
            event.data,
          );
        }
      } catch (_) {
        // Ignore parsing errors
      }
    });
  }

  void _connectToAllDevicesWebSocket() {
    _webSocketManager.connect(path: '/devices/events');
    _webSocketManager.messageStream.listen((data) {
      try {
        final event = DeviceEvent.fromJson(data as Map<String, dynamic>);
        _allEventsController?.add(event);

        // Also forward to device-specific controller if exists
        _eventControllers[event.deviceId]?.add(event);

        // Update local cache with new state if applicable
        if (event.type == DeviceEventType.stateChanged) {
          _localDataSource.updateDeviceState(
            event.deviceId,
            event.data,
          );
        }
      } catch (_) {
        // Ignore parsing errors
      }
    });
  }
}
