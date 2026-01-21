import 'package:equatable/equatable.dart';

/// Represents a command to be sent to a device
class DeviceCommand extends Equatable {
  /// Creates a DeviceCommand
  const DeviceCommand({
    required this.type,
    required this.deviceId,
    this.parameters = const {},
    this.timestamp,
  });

  /// Type of command
  final DeviceCommandType type;

  /// Target device ID
  final String deviceId;

  /// Command parameters
  final Map<String, dynamic> parameters;

  /// When the command was created
  final DateTime? timestamp;

  /// Converts to JSON
  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'deviceId': deviceId,
      'parameters': parameters,
      'timestamp': (timestamp ?? DateTime.now()).toIso8601String(),
    };
  }

  /// Creates from JSON
  factory DeviceCommand.fromJson(Map<String, dynamic> json) {
    return DeviceCommand(
      type: DeviceCommandType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => DeviceCommandType.custom,
      ),
      deviceId: json['deviceId'] as String,
      parameters: Map<String, dynamic>.from(
        json['parameters'] as Map? ?? {},
      ),
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : null,
    );
  }

  @override
  List<Object?> get props => [type, deviceId, parameters, timestamp];
}

/// Types of device commands
enum DeviceCommandType {
  /// Turn device on
  powerOn,

  /// Turn device off
  powerOff,

  /// Set temperature
  setTemperature,

  /// Set cooking mode
  setMode,

  /// Start timer
  startTimer,

  /// Stop timer
  stopTimer,

  /// Pause operation
  pause,

  /// Resume operation
  resume,

  /// Start preset program
  startPreset,

  /// Cancel current operation
  cancel,

  /// Preheat device
  preheat,

  /// Start cooking
  startCooking,

  /// Set fan speed (for hoods)
  setFanSpeed,

  /// Toggle light
  toggleLight,

  /// Set multiple parameters at once
  setParameters,

  /// Tare scale
  tare,

  /// Custom command
  custom;

  /// Display name for the command type
  String get displayName {
    return switch (this) {
      DeviceCommandType.powerOn => 'Power On',
      DeviceCommandType.powerOff => 'Power Off',
      DeviceCommandType.setTemperature => 'Set Temperature',
      DeviceCommandType.setMode => 'Set Mode',
      DeviceCommandType.startTimer => 'Start Timer',
      DeviceCommandType.stopTimer => 'Stop Timer',
      DeviceCommandType.pause => 'Pause',
      DeviceCommandType.resume => 'Resume',
      DeviceCommandType.startPreset => 'Start Preset',
      DeviceCommandType.cancel => 'Cancel',
      DeviceCommandType.preheat => 'Preheat',
      DeviceCommandType.startCooking => 'Start Cooking',
      DeviceCommandType.setFanSpeed => 'Set Fan Speed',
      DeviceCommandType.toggleLight => 'Toggle Light',
      DeviceCommandType.setParameters => 'Set Parameters',
      DeviceCommandType.tare => 'Tare',
      DeviceCommandType.custom => 'Custom',
    };
  }
}

/// Result of a device command execution
class DeviceCommandResult extends Equatable {
  /// Creates a DeviceCommandResult
  const DeviceCommandResult({
    required this.success,
    required this.command,
    this.message,
    this.errorCode,
    this.data,
  });

  /// Whether the command was successful
  final bool success;

  /// The original command
  final DeviceCommand command;

  /// Result message
  final String? message;

  /// Error code if failed
  final String? errorCode;

  /// Additional result data
  final Map<String, dynamic>? data;

  /// Creates a successful result
  factory DeviceCommandResult.success({
    required DeviceCommand command,
    String? message,
    Map<String, dynamic>? data,
  }) {
    return DeviceCommandResult(
      success: true,
      command: command,
      message: message,
      data: data,
    );
  }

  /// Creates a failed result
  factory DeviceCommandResult.failure({
    required DeviceCommand command,
    required String message,
    String? errorCode,
  }) {
    return DeviceCommandResult(
      success: false,
      command: command,
      message: message,
      errorCode: errorCode,
    );
  }

  @override
  List<Object?> get props => [success, command, message, errorCode, data];
}

/// Represents a device preset/program
class DevicePreset extends Equatable {
  /// Creates a DevicePreset
  const DevicePreset({
    required this.id,
    required this.name,
    required this.deviceType,
    this.description,
    this.iconName,
    this.temperature,
    this.duration,
    this.mode,
    this.parameters = const {},
  });

  /// Unique identifier
  final String id;

  /// Preset name
  final String name;

  /// Device type this preset is for
  final String deviceType;

  /// Description
  final String? description;

  /// Icon name
  final String? iconName;

  /// Target temperature
  final double? temperature;

  /// Duration in minutes
  final int? duration;

  /// Cooking mode
  final String? mode;

  /// Additional parameters
  final Map<String, dynamic> parameters;

  /// Formatted duration
  String get formattedDuration {
    if (duration == null) return '';
    if (duration! < 60) return '$duration min';
    final hours = duration! ~/ 60;
    final mins = duration! % 60;
    if (mins == 0) return '$hours hr';
    return '$hours hr $mins min';
  }

  @override
  List<Object?> get props => [
        id,
        name,
        deviceType,
        description,
        iconName,
        temperature,
        duration,
        mode,
        parameters,
      ];
}
