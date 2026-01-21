import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/cooking_mode/domain/entities/cooking_session.dart';
import 'package:demiand_ai/features/cooking_mode/domain/repositories/cooking_mode_repository.dart';
import 'package:demiand_ai/features/devices/domain/entities/device.dart';
import 'package:demiand_ai/features/recipes/domain/entities/recipe.dart';
import 'package:fpdart/fpdart.dart';

/// Use case for starting a cooking session
class StartCookingSessionUseCase {
  /// Creates a StartCookingSessionUseCase
  const StartCookingSessionUseCase(this._repository);

  final CookingModeRepository _repository;

  /// Starts a new cooking session
  Future<Either<Failure, CookingSession>> call({
    required Recipe recipe,
    int? servings,
    List<Device>? devices,
  }) {
    return _repository.startSession(
      recipe: recipe,
      servings: servings,
      devices: devices,
    );
  }
}

/// Use case for getting a cooking session
class GetCookingSessionUseCase {
  /// Creates a GetCookingSessionUseCase
  const GetCookingSessionUseCase(this._repository);

  final CookingModeRepository _repository;

  /// Gets a cooking session
  Future<Either<Failure, CookingSession>> call(String sessionId) {
    return _repository.getSession(sessionId);
  }
}

/// Use case for navigating steps
class NavigateStepUseCase {
  /// Creates a NavigateStepUseCase
  const NavigateStepUseCase(this._repository);

  final CookingModeRepository _repository;

  /// Goes to next step
  Future<Either<Failure, CookingSession>> next(String sessionId) {
    return _repository.nextStep(sessionId);
  }

  /// Goes to previous step
  Future<Either<Failure, CookingSession>> previous(String sessionId) {
    return _repository.previousStep(sessionId);
  }

  /// Goes to specific step
  Future<Either<Failure, CookingSession>> goTo(String sessionId, int stepIndex) {
    return _repository.goToStep(sessionId, stepIndex);
  }
}

/// Use case for controlling session state
class ControlSessionUseCase {
  /// Creates a ControlSessionUseCase
  const ControlSessionUseCase(this._repository);

  final CookingModeRepository _repository;

  /// Pauses the session
  Future<Either<Failure, CookingSession>> pause(String sessionId) {
    return _repository.pauseSession(sessionId);
  }

  /// Resumes the session
  Future<Either<Failure, CookingSession>> resume(String sessionId) {
    return _repository.resumeSession(sessionId);
  }

  /// Completes the session
  Future<Either<Failure, CookingSession>> complete(String sessionId) {
    return _repository.completeSession(sessionId);
  }

  /// Cancels the session
  Future<Either<Failure, void>> cancel(String sessionId) {
    return _repository.cancelSession(sessionId);
  }
}

/// Use case for managing device connections
class ManageDeviceConnectionUseCase {
  /// Creates a ManageDeviceConnectionUseCase
  const ManageDeviceConnectionUseCase(this._repository);

  final CookingModeRepository _repository;

  /// Connects a device
  Future<Either<Failure, CookingSession>> connect({
    required String sessionId,
    required Device device,
  }) {
    return _repository.connectDevice(sessionId: sessionId, device: device);
  }

  /// Disconnects a device
  Future<Either<Failure, CookingSession>> disconnect({
    required String sessionId,
    required String deviceId,
  }) {
    return _repository.disconnectDevice(sessionId: sessionId, deviceId: deviceId);
  }

  /// Gets compatible devices
  Future<Either<Failure, List<Device>>> getCompatible(Recipe recipe) {
    return _repository.getCompatibleDevices(recipe);
  }
}

/// Use case for sending device commands
class SendDeviceCommandUseCase {
  /// Creates a SendDeviceCommandUseCase
  const SendDeviceCommandUseCase(this._repository);

  final CookingModeRepository _repository;

  /// Sends a command to device
  Future<Either<Failure, void>> call({
    required String sessionId,
    required String deviceId,
    required String command,
    Map<String, dynamic>? parameters,
  }) {
    return _repository.sendDeviceCommand(
      sessionId: sessionId,
      deviceId: deviceId,
      command: command,
      parameters: parameters,
    );
  }

  /// Executes device action for current step
  Future<Either<Failure, void>> executeStepAction(String sessionId) {
    return _repository.executeStepDeviceAction(sessionId);
  }
}

/// Use case for managing timers
class ManageTimerUseCase {
  /// Creates a ManageTimerUseCase
  const ManageTimerUseCase(this._repository);

  final CookingModeRepository _repository;

  /// Starts a timer
  Future<Either<Failure, CookingTimer>> start({
    required String sessionId,
    required String label,
    required int durationSeconds,
    int? stepIndex,
    String? deviceId,
  }) {
    return _repository.startTimer(
      sessionId: sessionId,
      label: label,
      durationSeconds: durationSeconds,
      stepIndex: stepIndex,
      deviceId: deviceId,
    );
  }

  /// Pauses a timer
  Future<Either<Failure, CookingTimer>> pause({
    required String sessionId,
    required String timerId,
  }) {
    return _repository.pauseTimer(sessionId: sessionId, timerId: timerId);
  }

  /// Resumes a timer
  Future<Either<Failure, CookingTimer>> resume({
    required String sessionId,
    required String timerId,
  }) {
    return _repository.resumeTimer(sessionId: sessionId, timerId: timerId);
  }

  /// Cancels a timer
  Future<Either<Failure, void>> cancel({
    required String sessionId,
    required String timerId,
  }) {
    return _repository.cancelTimer(sessionId: sessionId, timerId: timerId);
  }
}

/// Use case for subscribing to updates
class SubscribeToCookingUpdatesUseCase {
  /// Creates a SubscribeToCookingUpdatesUseCase
  const SubscribeToCookingUpdatesUseCase(this._repository);

  final CookingModeRepository _repository;

  /// Subscribes to session updates
  Stream<CookingSession> session(String sessionId) {
    return _repository.subscribeToSession(sessionId);
  }

  /// Subscribes to timer updates
  Stream<List<CookingTimer>> timers(String sessionId) {
    return _repository.subscribeToTimers(sessionId);
  }
}

/// Use case for getting cooking history
class GetCookingHistoryUseCase {
  /// Creates a GetCookingHistoryUseCase
  const GetCookingHistoryUseCase(this._repository);

  final CookingModeRepository _repository;

  /// Gets cooking history
  Future<Either<Failure, List<CookingSession>>> call({
    int limit = 20,
    int offset = 0,
  }) {
    return _repository.getCookingHistory(limit: limit, offset: offset);
  }
}
