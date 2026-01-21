import 'package:demiand_ai/core/api/api_client.dart';
import 'package:demiand_ai/core/api/api_endpoints.dart';
import 'package:demiand_ai/core/error/exceptions.dart';
import 'package:demiand_ai/features/devices/data/models/device_model.dart';
import 'package:demiand_ai/features/devices/domain/entities/device.dart';
import 'package:demiand_ai/features/devices/domain/entities/device_command.dart';
import 'package:demiand_ai/features/devices/domain/entities/device_event.dart';
import 'package:demiand_ai/features/devices/domain/repositories/device_repository.dart';

/// Remote data source interface for devices
abstract class DeviceRemoteDataSource {
  /// Gets all devices
  Future<List<DeviceModel>> getDevices();

  /// Gets a device by ID
  Future<DeviceModel> getDeviceById(String deviceId);

  /// Registers a new device
  Future<DeviceModel> registerDevice({
    required String pairingCode,
    required String name,
  });

  /// Removes a device
  Future<void> removeDevice(String deviceId);

  /// Updates a device
  Future<DeviceModel> updateDevice({
    required String deviceId,
    String? name,
    Map<String, dynamic>? settings,
  });

  /// Sends a command to a device
  Future<DeviceCommandResult> sendCommand(DeviceCommand command);

  /// Gets presets for a device type
  Future<List<DevicePreset>> getPresets(DeviceType deviceType);

  /// Gets usage statistics for a device
  Future<DeviceUsageStats> getUsageStats(String deviceId);

  /// Starts firmware update
  Future<void> startFirmwareUpdate(String deviceId);

  /// Gets event history
  Future<List<DeviceEvent>> getEventHistory({
    required String deviceId,
    DateTime? startDate,
    DateTime? endDate,
    int limit = 50,
  });

  /// Pings a device
  Future<bool> pingDevice(String deviceId);

  /// Scans for available devices
  Future<List<DiscoveredDevice>> scanForDevices();
}

/// Implementation of DeviceRemoteDataSource
class DeviceRemoteDataSourceImpl implements DeviceRemoteDataSource {
  /// Creates a DeviceRemoteDataSourceImpl
  DeviceRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<DeviceModel>> getDevices() async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.devices,
      );

      final devices = (response['devices'] as List<dynamic>)
          .map((e) => DeviceModel.fromJson(e as Map<String, dynamic>))
          .toList();

      return devices;
    } catch (e) {
      throw ServerException('Failed to get devices: $e');
    }
  }

  @override
  Future<DeviceModel> getDeviceById(String deviceId) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '${ApiEndpoints.devices}/$deviceId',
      );

      return DeviceModel.fromJson(response);
    } catch (e) {
      throw ServerException('Failed to get device: $e');
    }
  }

  @override
  Future<DeviceModel> registerDevice({
    required String pairingCode,
    required String name,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '${ApiEndpoints.devices}/register',
        data: {
          'pairingCode': pairingCode,
          'name': name,
        },
      );

      return DeviceModel.fromJson(response);
    } catch (e) {
      throw ServerException('Failed to register device: $e');
    }
  }

  @override
  Future<void> removeDevice(String deviceId) async {
    try {
      await _apiClient.delete<void>('${ApiEndpoints.devices}/$deviceId');
    } catch (e) {
      throw ServerException('Failed to remove device: $e');
    }
  }

  @override
  Future<DeviceModel> updateDevice({
    required String deviceId,
    String? name,
    Map<String, dynamic>? settings,
  }) async {
    try {
      final response = await _apiClient.put<Map<String, dynamic>>(
        '${ApiEndpoints.devices}/$deviceId',
        data: {
          if (name != null) 'name': name,
          if (settings != null) 'settings': settings,
        },
      );

      return DeviceModel.fromJson(response);
    } catch (e) {
      throw ServerException('Failed to update device: $e');
    }
  }

  @override
  Future<DeviceCommandResult> sendCommand(DeviceCommand command) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '${ApiEndpoints.devices}/${command.deviceId}/command',
        data: command.toJson(),
      );

      final success = response['success'] as bool? ?? false;
      final message = response['message'] as String?;

      if (success) {
        return DeviceCommandResult.success(
          command: command,
          message: message,
          data: response['data'] as Map<String, dynamic>?,
        );
      } else {
        return DeviceCommandResult.failure(
          command: command,
          message: message ?? 'Command failed',
          errorCode: response['errorCode'] as String?,
        );
      }
    } catch (e) {
      throw ServerException('Failed to send command: $e');
    }
  }

  @override
  Future<List<DevicePreset>> getPresets(DeviceType deviceType) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '${ApiEndpoints.devices}/presets',
        queryParameters: {'type': deviceType.name},
      );

      return (response['presets'] as List<dynamic>)
          .map((e) => _parsePreset(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw ServerException('Failed to get presets: $e');
    }
  }

  @override
  Future<DeviceUsageStats> getUsageStats(String deviceId) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '${ApiEndpoints.devices}/$deviceId/stats',
      );

      return _parseUsageStats(deviceId, response);
    } catch (e) {
      throw ServerException('Failed to get usage stats: $e');
    }
  }

  @override
  Future<void> startFirmwareUpdate(String deviceId) async {
    try {
      await _apiClient.post<void>(
        '${ApiEndpoints.devices}/$deviceId/firmware/update',
      );
    } catch (e) {
      throw ServerException('Failed to start firmware update: $e');
    }
  }

  @override
  Future<List<DeviceEvent>> getEventHistory({
    required String deviceId,
    DateTime? startDate,
    DateTime? endDate,
    int limit = 50,
  }) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '${ApiEndpoints.devices}/$deviceId/events',
        queryParameters: {
          if (startDate != null) 'startDate': startDate.toIso8601String(),
          if (endDate != null) 'endDate': endDate.toIso8601String(),
          'limit': limit,
        },
      );

      return (response['events'] as List<dynamic>)
          .map((e) => DeviceEvent.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw ServerException('Failed to get event history: $e');
    }
  }

  @override
  Future<bool> pingDevice(String deviceId) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '${ApiEndpoints.devices}/$deviceId/ping',
      );

      return response['reachable'] as bool? ?? false;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<List<DiscoveredDevice>> scanForDevices() async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '${ApiEndpoints.devices}/scan',
      );

      return (response['devices'] as List<dynamic>)
          .map((e) => _parseDiscoveredDevice(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw ServerException('Failed to scan for devices: $e');
    }
  }

  DevicePreset _parsePreset(Map<String, dynamic> json) {
    return DevicePreset(
      id: json['id'] as String,
      name: json['name'] as String,
      deviceType: json['deviceType'] as String,
      description: json['description'] as String?,
      iconName: json['iconName'] as String?,
      temperature: (json['temperature'] as num?)?.toDouble(),
      duration: json['duration'] as int?,
      mode: json['mode'] as String?,
      parameters: Map<String, dynamic>.from(json['parameters'] as Map? ?? {}),
    );
  }

  DeviceUsageStats _parseUsageStats(String deviceId, Map<String, dynamic> json) {
    return DeviceUsageStats(
      deviceId: deviceId,
      totalUsageMinutes: json['totalUsageMinutes'] as int? ?? 0,
      usageCount: json['usageCount'] as int? ?? 0,
      mostUsedMode: json['mostUsedMode'] as String?,
      averageUsageDuration: (json['averageUsageDuration'] as num?)?.toDouble() ?? 0,
      lastUsed: json['lastUsed'] != null
          ? DateTime.parse(json['lastUsed'] as String)
          : null,
      energyConsumed: (json['energyConsumed'] as num?)?.toDouble(),
      usageByDay: Map<int, int>.from(
        (json['usageByDay'] as Map?)?.map(
              (key, value) => MapEntry(int.parse(key.toString()), value as int),
            ) ??
            {},
      ),
      usageByMode: Map<String, int>.from(json['usageByMode'] as Map? ?? {}),
    );
  }

  DiscoveredDevice _parseDiscoveredDevice(Map<String, dynamic> json) {
    return DiscoveredDevice(
      pairingCode: json['pairingCode'] as String,
      type: DeviceType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => DeviceType.other,
      ),
      model: json['model'] as String,
      manufacturer: json['manufacturer'] as String?,
      signalStrength: json['signalStrength'] as int?,
    );
  }
}
