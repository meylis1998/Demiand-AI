import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/devices/domain/entities/device.dart';
import 'package:demiand_ai/features/devices/domain/entities/device_command.dart';
import 'package:demiand_ai/features/devices/domain/entities/device_event.dart';
import 'package:fpdart/fpdart.dart';

/// Repository interface for device operations
abstract class DeviceRepository {
  /// Gets all registered devices
  Future<Either<Failure, List<Device>>> getDevices();

  /// Gets a specific device by ID
  Future<Either<Failure, Device>> getDeviceById(String deviceId);

  /// Registers a new device
  Future<Either<Failure, Device>> registerDevice({
    required String pairingCode,
    required String name,
  });

  /// Removes a device
  Future<Either<Failure, void>> removeDevice(String deviceId);

  /// Updates device settings
  Future<Either<Failure, Device>> updateDevice({
    required String deviceId,
    String? name,
    Map<String, dynamic>? settings,
  });

  /// Sends a command to a device
  Future<Either<Failure, DeviceCommandResult>> sendCommand(DeviceCommand command);

  /// Gets available presets for a device type
  Future<Either<Failure, List<DevicePreset>>> getPresets(DeviceType deviceType);

  /// Gets device usage statistics
  Future<Either<Failure, DeviceUsageStats>> getUsageStats(String deviceId);

  /// Starts device firmware update
  Future<Either<Failure, void>> startFirmwareUpdate(String deviceId);

  /// Connects to device WebSocket for real-time updates
  Stream<DeviceEvent> subscribeToDeviceEvents(String deviceId);

  /// Subscribes to all device events
  Stream<DeviceEvent> subscribeToAllEvents();

  /// Disconnects from device WebSocket
  Future<void> unsubscribeFromDevice(String deviceId);

  /// Gets device event history
  Future<Either<Failure, List<DeviceEvent>>> getEventHistory({
    required String deviceId,
    DateTime? startDate,
    DateTime? endDate,
    int limit = 50,
  });

  /// Checks if device is reachable
  Future<Either<Failure, bool>> pingDevice(String deviceId);

  /// Scans for available devices to pair
  Future<Either<Failure, List<DiscoveredDevice>>> scanForDevices();
}

/// A device discovered during scanning
class DiscoveredDevice {
  /// Creates a DiscoveredDevice
  const DiscoveredDevice({
    required this.pairingCode,
    required this.type,
    required this.model,
    this.manufacturer,
    this.signalStrength,
  });

  /// Pairing code for registration
  final String pairingCode;

  /// Device type
  final DeviceType type;

  /// Device model name
  final String model;

  /// Manufacturer
  final String? manufacturer;

  /// Signal strength (0-100)
  final int? signalStrength;
}
