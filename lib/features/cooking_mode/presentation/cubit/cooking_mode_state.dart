import 'package:demiand_ai/features/cooking_mode/domain/entities/cooking_session.dart';
import 'package:demiand_ai/features/devices/domain/entities/device.dart';
import 'package:equatable/equatable.dart';

/// State for cooking mode
sealed class CookingModeState extends Equatable {
  const CookingModeState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class CookingModeInitial extends CookingModeState {
  const CookingModeInitial();
}

/// Loading state
class CookingModeLoading extends CookingModeState {
  const CookingModeLoading();
}

/// Active cooking session state
class CookingModeActive extends CookingModeState {
  const CookingModeActive({
    required this.session,
    this.availableDevices = const [],
    this.isExecutingAction = false,
    this.message,
  });

  /// Current session
  final CookingSession session;

  /// Available devices for connection
  final List<Device> availableDevices;

  /// Whether a device action is being executed
  final bool isExecutingAction;

  /// Optional message to display
  final String? message;

  CookingModeActive copyWith({
    CookingSession? session,
    List<Device>? availableDevices,
    bool? isExecutingAction,
    String? message,
  }) {
    return CookingModeActive(
      session: session ?? this.session,
      availableDevices: availableDevices ?? this.availableDevices,
      isExecutingAction: isExecutingAction ?? this.isExecutingAction,
      message: message,
    );
  }

  @override
  List<Object?> get props => [
        session,
        availableDevices,
        isExecutingAction,
        message,
      ];
}

/// Session completed state
class CookingModeCompleted extends CookingModeState {
  const CookingModeCompleted({
    required this.session,
  });

  /// Completed session
  final CookingSession session;

  @override
  List<Object?> get props => [session];
}

/// Error state
class CookingModeError extends CookingModeState {
  const CookingModeError({
    required this.message,
    this.session,
  });

  /// Error message
  final String message;

  /// Session if available
  final CookingSession? session;

  @override
  List<Object?> get props => [message, session];
}
