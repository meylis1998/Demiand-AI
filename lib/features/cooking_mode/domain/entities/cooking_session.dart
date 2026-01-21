import 'package:demiand_ai/features/devices/domain/entities/device.dart';
import 'package:demiand_ai/features/recipes/domain/entities/recipe.dart';
import 'package:equatable/equatable.dart';

/// Represents an active cooking session
class CookingSession extends Equatable {
  /// Creates a CookingSession
  const CookingSession({
    required this.id,
    required this.recipe,
    required this.currentStepIndex,
    required this.status,
    this.connectedDevices = const [],
    this.startedAt,
    this.completedAt,
    this.servings,
    this.activeTimers = const [],
    this.notes,
  });

  /// Unique session identifier
  final String id;

  /// Recipe being cooked
  final Recipe recipe;

  /// Current step index (0-based)
  final int currentStepIndex;

  /// Session status
  final CookingSessionStatus status;

  /// Connected devices for this session
  final List<ConnectedCookingDevice> connectedDevices;

  /// When the session started
  final DateTime? startedAt;

  /// When the session was completed
  final DateTime? completedAt;

  /// Number of servings being prepared
  final int? servings;

  /// Active timers
  final List<CookingTimer> activeTimers;

  /// User notes during cooking
  final String? notes;

  /// Current step
  RecipeStep get currentStep => recipe.steps[currentStepIndex];

  /// Whether on last step
  bool get isLastStep => currentStepIndex >= recipe.steps.length - 1;

  /// Whether on first step
  bool get isFirstStep => currentStepIndex == 0;

  /// Progress percentage (0-100)
  double get progress =>
      ((currentStepIndex + 1) / recipe.steps.length) * 100;

  /// Whether session is active
  bool get isActive =>
      status == CookingSessionStatus.inProgress ||
      status == CookingSessionStatus.paused;

  /// Gets device for current step
  ConnectedCookingDevice? getDeviceForCurrentStep() {
    final deviceAction = currentStep.deviceAction;
    if (deviceAction == null) return null;

    return connectedDevices.firstWhere(
      (d) => d.device.type.name.toLowerCase() == deviceAction.deviceType.toLowerCase(),
      orElse: () => connectedDevices.first,
    );
  }

  /// Creates a copy with modified fields
  CookingSession copyWith({
    String? id,
    Recipe? recipe,
    int? currentStepIndex,
    CookingSessionStatus? status,
    List<ConnectedCookingDevice>? connectedDevices,
    DateTime? startedAt,
    DateTime? completedAt,
    int? servings,
    List<CookingTimer>? activeTimers,
    String? notes,
  }) {
    return CookingSession(
      id: id ?? this.id,
      recipe: recipe ?? this.recipe,
      currentStepIndex: currentStepIndex ?? this.currentStepIndex,
      status: status ?? this.status,
      connectedDevices: connectedDevices ?? this.connectedDevices,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      servings: servings ?? this.servings,
      activeTimers: activeTimers ?? this.activeTimers,
      notes: notes ?? this.notes,
    );
  }

  @override
  List<Object?> get props => [
        id,
        recipe,
        currentStepIndex,
        status,
        connectedDevices,
        startedAt,
        completedAt,
        servings,
        activeTimers,
        notes,
      ];
}

/// Status of a cooking session
enum CookingSessionStatus {
  /// Not started
  notStarted,

  /// In progress
  inProgress,

  /// Paused
  paused,

  /// Completed successfully
  completed,

  /// Cancelled by user
  cancelled,

  /// Error occurred
  error,
}

/// A device connected to a cooking session
class ConnectedCookingDevice extends Equatable {
  /// Creates a ConnectedCookingDevice
  const ConnectedCookingDevice({
    required this.device,
    required this.connectionStatus,
    this.lastCommand,
    this.lastCommandTime,
  });

  /// The device
  final Device device;

  /// Connection status
  final DeviceConnectionStatus connectionStatus;

  /// Last command sent to device
  final String? lastCommand;

  /// When last command was sent
  final DateTime? lastCommandTime;

  @override
  List<Object?> get props => [
        device,
        connectionStatus,
        lastCommand,
        lastCommandTime,
      ];
}

/// Device connection status for cooking mode
enum DeviceConnectionStatus {
  /// Disconnected
  disconnected,

  /// Connecting
  connecting,

  /// Connected and ready
  connected,

  /// Connection error
  error,
}

/// A timer during cooking
class CookingTimer extends Equatable {
  /// Creates a CookingTimer
  const CookingTimer({
    required this.id,
    required this.label,
    required this.totalSeconds,
    required this.remainingSeconds,
    required this.stepIndex,
    this.deviceId,
    this.isRunning = true,
  });

  /// Timer identifier
  final String id;

  /// Display label
  final String label;

  /// Total duration in seconds
  final int totalSeconds;

  /// Remaining time in seconds
  final int remainingSeconds;

  /// Associated step index
  final int stepIndex;

  /// Associated device ID (if device-managed timer)
  final String? deviceId;

  /// Whether timer is currently running
  final bool isRunning;

  /// Progress (0-1)
  double get progress => 1 - (remainingSeconds / totalSeconds);

  /// Whether timer is complete
  bool get isComplete => remainingSeconds <= 0;

  /// Formatted remaining time
  String get formattedTime {
    final minutes = remainingSeconds ~/ 60;
    final seconds = remainingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  /// Creates a copy with modified fields
  CookingTimer copyWith({
    String? id,
    String? label,
    int? totalSeconds,
    int? remainingSeconds,
    int? stepIndex,
    String? deviceId,
    bool? isRunning,
  }) {
    return CookingTimer(
      id: id ?? this.id,
      label: label ?? this.label,
      totalSeconds: totalSeconds ?? this.totalSeconds,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      stepIndex: stepIndex ?? this.stepIndex,
      deviceId: deviceId ?? this.deviceId,
      isRunning: isRunning ?? this.isRunning,
    );
  }

  @override
  List<Object?> get props => [
        id,
        label,
        totalSeconds,
        remainingSeconds,
        stepIndex,
        deviceId,
        isRunning,
      ];
}
