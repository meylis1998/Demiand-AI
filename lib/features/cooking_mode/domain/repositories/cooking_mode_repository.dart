import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/cooking_mode/domain/entities/cooking_session.dart';
import 'package:demiand_ai/features/devices/domain/entities/device.dart';
import 'package:demiand_ai/features/recipes/domain/entities/recipe.dart';
import 'package:fpdart/fpdart.dart';

/// Repository interface for cooking mode operations
abstract class CookingModeRepository {
  /// Starts a new cooking session
  Future<Either<Failure, CookingSession>> startSession({
    required Recipe recipe,
    int? servings,
    List<Device>? devices,
  });

  /// Gets an active cooking session
  Future<Either<Failure, CookingSession>> getSession(String sessionId);

  /// Gets all active sessions
  Future<Either<Failure, List<CookingSession>>> getActiveSessions();

  /// Updates session state
  Future<Either<Failure, CookingSession>> updateSession(CookingSession session);

  /// Moves to next step
  Future<Either<Failure, CookingSession>> nextStep(String sessionId);

  /// Moves to previous step
  Future<Either<Failure, CookingSession>> previousStep(String sessionId);

  /// Jumps to a specific step
  Future<Either<Failure, CookingSession>> goToStep(
    String sessionId,
    int stepIndex,
  );

  /// Pauses the session
  Future<Either<Failure, CookingSession>> pauseSession(String sessionId);

  /// Resumes the session
  Future<Either<Failure, CookingSession>> resumeSession(String sessionId);

  /// Completes the session
  Future<Either<Failure, CookingSession>> completeSession(String sessionId);

  /// Cancels the session
  Future<Either<Failure, void>> cancelSession(String sessionId);

  /// Connects a device to the session
  Future<Either<Failure, CookingSession>> connectDevice({
    required String sessionId,
    required Device device,
  });

  /// Disconnects a device from the session
  Future<Either<Failure, CookingSession>> disconnectDevice({
    required String sessionId,
    required String deviceId,
  });

  /// Sends a command to a connected device
  Future<Either<Failure, void>> sendDeviceCommand({
    required String sessionId,
    required String deviceId,
    required String command,
    Map<String, dynamic>? parameters,
  });

  /// Executes the device action for current step
  Future<Either<Failure, void>> executeStepDeviceAction(String sessionId);

  /// Starts a timer
  Future<Either<Failure, CookingTimer>> startTimer({
    required String sessionId,
    required String label,
    required int durationSeconds,
    int? stepIndex,
    String? deviceId,
  });

  /// Pauses a timer
  Future<Either<Failure, CookingTimer>> pauseTimer({
    required String sessionId,
    required String timerId,
  });

  /// Resumes a timer
  Future<Either<Failure, CookingTimer>> resumeTimer({
    required String sessionId,
    required String timerId,
  });

  /// Cancels a timer
  Future<Either<Failure, void>> cancelTimer({
    required String sessionId,
    required String timerId,
  });

  /// Subscribes to session updates
  Stream<CookingSession> subscribeToSession(String sessionId);

  /// Subscribes to timer updates
  Stream<List<CookingTimer>> subscribeToTimers(String sessionId);

  /// Adds a note to the session
  Future<Either<Failure, CookingSession>> addNote({
    required String sessionId,
    required String note,
  });

  /// Gets compatible devices for a recipe
  Future<Either<Failure, List<Device>>> getCompatibleDevices(Recipe recipe);

  /// Gets cooking history
  Future<Either<Failure, List<CookingSession>>> getCookingHistory({
    int limit = 20,
    int offset = 0,
  });
}
