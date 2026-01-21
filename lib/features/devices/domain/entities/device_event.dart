import 'package:demiand_ai/features/devices/domain/entities/device.dart';
import 'package:equatable/equatable.dart';

/// Represents a real-time event from a device
class DeviceEvent extends Equatable {
  /// Creates a DeviceEvent
  const DeviceEvent({
    required this.type,
    required this.deviceId,
    required this.timestamp,
    this.data = const {},
    this.message,
  });

  /// Type of event
  final DeviceEventType type;

  /// Device that emitted the event
  final String deviceId;

  /// When the event occurred
  final DateTime timestamp;

  /// Event data
  final Map<String, dynamic> data;

  /// Human-readable message
  final String? message;

  /// Creates from JSON
  factory DeviceEvent.fromJson(Map<String, dynamic> json) {
    return DeviceEvent(
      type: DeviceEventType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => DeviceEventType.custom,
      ),
      deviceId: json['deviceId'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      data: Map<String, dynamic>.from(json['data'] as Map? ?? {}),
      message: json['message'] as String?,
    );
  }

  /// Converts to JSON
  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'deviceId': deviceId,
      'timestamp': timestamp.toIso8601String(),
      'data': data,
      'message': message,
    };
  }

  @override
  List<Object?> get props => [type, deviceId, timestamp, data, message];
}

/// Types of device events
enum DeviceEventType {
  /// Device came online
  connected,

  /// Device went offline
  disconnected,

  /// Device state changed
  stateChanged,

  /// Temperature changed
  temperatureChanged,

  /// Timer updated
  timerUpdated,

  /// Timer finished
  timerFinished,

  /// Cooking started
  cookingStarted,

  /// Cooking finished
  cookingFinished,

  /// Preheating started
  preheatingStarted,

  /// Preheating finished
  preheatingFinished,

  /// Error occurred
  error,

  /// Error cleared
  errorCleared,

  /// Command executed
  commandExecuted,

  /// Firmware update available
  firmwareUpdateAvailable,

  /// Firmware update progress
  firmwareUpdateProgress,

  /// Firmware update completed
  firmwareUpdateCompleted,

  /// Custom event
  custom;

  /// Display name for the event type
  String get displayName {
    return switch (this) {
      DeviceEventType.connected => 'Connected',
      DeviceEventType.disconnected => 'Disconnected',
      DeviceEventType.stateChanged => 'State Changed',
      DeviceEventType.temperatureChanged => 'Temperature Changed',
      DeviceEventType.timerUpdated => 'Timer Updated',
      DeviceEventType.timerFinished => 'Timer Finished',
      DeviceEventType.cookingStarted => 'Cooking Started',
      DeviceEventType.cookingFinished => 'Cooking Finished',
      DeviceEventType.preheatingStarted => 'Preheating Started',
      DeviceEventType.preheatingFinished => 'Preheating Finished',
      DeviceEventType.error => 'Error',
      DeviceEventType.errorCleared => 'Error Cleared',
      DeviceEventType.commandExecuted => 'Command Executed',
      DeviceEventType.firmwareUpdateAvailable => 'Update Available',
      DeviceEventType.firmwareUpdateProgress => 'Update Progress',
      DeviceEventType.firmwareUpdateCompleted => 'Update Completed',
      DeviceEventType.custom => 'Event',
    };
  }

  /// Whether this is an important event that should notify the user
  bool get isImportant {
    return switch (this) {
      DeviceEventType.timerFinished ||
      DeviceEventType.cookingFinished ||
      DeviceEventType.preheatingFinished ||
      DeviceEventType.error ||
      DeviceEventType.firmwareUpdateAvailable =>
        true,
      _ => false,
    };
  }
}

/// Snapshot of device state for history
class DeviceStateSnapshot extends Equatable {
  /// Creates a DeviceStateSnapshot
  const DeviceStateSnapshot({
    required this.deviceId,
    required this.timestamp,
    required this.state,
  });

  /// Device ID
  final String deviceId;

  /// When the snapshot was taken
  final DateTime timestamp;

  /// The state at that time
  final DeviceState state;

  @override
  List<Object?> get props => [deviceId, timestamp, state];
}

/// Usage statistics for a device
class DeviceUsageStats extends Equatable {
  /// Creates DeviceUsageStats
  const DeviceUsageStats({
    required this.deviceId,
    required this.totalUsageMinutes,
    required this.usageCount,
    required this.mostUsedMode,
    required this.averageUsageDuration,
    this.lastUsed,
    this.energyConsumed,
    this.usageByDay = const {},
    this.usageByMode = const {},
  });

  /// Device ID
  final String deviceId;

  /// Total minutes of usage
  final int totalUsageMinutes;

  /// Total number of uses
  final int usageCount;

  /// Most frequently used mode
  final String? mostUsedMode;

  /// Average usage duration in minutes
  final double averageUsageDuration;

  /// Last time the device was used
  final DateTime? lastUsed;

  /// Energy consumed (kWh)
  final double? energyConsumed;

  /// Usage count by day of week (0=Sunday, 6=Saturday)
  final Map<int, int> usageByDay;

  /// Usage count by mode
  final Map<String, int> usageByMode;

  /// Formatted total usage time
  String get formattedTotalUsage {
    if (totalUsageMinutes < 60) return '$totalUsageMinutes min';
    final hours = totalUsageMinutes ~/ 60;
    final mins = totalUsageMinutes % 60;
    if (mins == 0) return '$hours hr';
    return '$hours hr $mins min';
  }

  @override
  List<Object?> get props => [
        deviceId,
        totalUsageMinutes,
        usageCount,
        mostUsedMode,
        averageUsageDuration,
        lastUsed,
        energyConsumed,
        usageByDay,
        usageByMode,
      ];
}
