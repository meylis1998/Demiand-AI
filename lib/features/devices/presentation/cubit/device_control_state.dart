import 'package:demiand_ai/features/devices/domain/entities/device.dart';
import 'package:demiand_ai/features/devices/domain/entities/device_command.dart';
import 'package:demiand_ai/features/devices/domain/entities/device_event.dart';
import 'package:equatable/equatable.dart';

/// Status of device control
enum DeviceControlStatus {
  /// Initial state
  initial,

  /// Loading device details
  loading,

  /// Successfully loaded
  loaded,

  /// Sending command
  sendingCommand,

  /// Command sent successfully
  commandSuccess,

  /// Error occurred
  error,
}

/// State for DeviceControlCubit
class DeviceControlState extends Equatable {
  /// Creates a DeviceControlState
  const DeviceControlState({
    this.status = DeviceControlStatus.initial,
    this.device,
    this.presets = const [],
    this.usageStats,
    this.recentEvents = const [],
    this.lastCommandResult,
    this.errorMessage,
    this.pendingCommands = const [],
  });

  /// Initial state
  const DeviceControlState.initial() : this();

  /// Current status
  final DeviceControlStatus status;

  /// Current device
  final Device? device;

  /// Available presets for this device
  final List<DevicePreset> presets;

  /// Usage statistics
  final DeviceUsageStats? usageStats;

  /// Recent events for this device
  final List<DeviceEvent> recentEvents;

  /// Result of last command
  final DeviceCommandResult? lastCommandResult;

  /// Error message if any
  final String? errorMessage;

  /// Commands currently being processed
  final List<DeviceCommand> pendingCommands;

  /// Whether device is online
  bool get isOnline => device?.status == DeviceStatus.online;

  /// Whether device is currently active
  bool get isActive => device?.isActive ?? false;

  /// Whether there's a pending command
  bool get hasPendingCommand => pendingCommands.isNotEmpty;

  /// Creates a copy with modified fields
  DeviceControlState copyWith({
    DeviceControlStatus? status,
    Device? device,
    List<DevicePreset>? presets,
    DeviceUsageStats? usageStats,
    List<DeviceEvent>? recentEvents,
    DeviceCommandResult? lastCommandResult,
    String? errorMessage,
    List<DeviceCommand>? pendingCommands,
  }) {
    return DeviceControlState(
      status: status ?? this.status,
      device: device ?? this.device,
      presets: presets ?? this.presets,
      usageStats: usageStats ?? this.usageStats,
      recentEvents: recentEvents ?? this.recentEvents,
      lastCommandResult: lastCommandResult ?? this.lastCommandResult,
      errorMessage: errorMessage,
      pendingCommands: pendingCommands ?? this.pendingCommands,
    );
  }

  @override
  List<Object?> get props => [
        status,
        device,
        presets,
        usageStats,
        recentEvents,
        lastCommandResult,
        errorMessage,
        pendingCommands,
      ];
}
