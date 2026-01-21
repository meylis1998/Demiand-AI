import 'dart:async';

import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/cooking_mode/domain/entities/cooking_session.dart';
import 'package:demiand_ai/features/cooking_mode/domain/repositories/cooking_mode_repository.dart';
import 'package:demiand_ai/features/devices/domain/entities/device.dart';
import 'package:demiand_ai/features/devices/domain/entities/device_command.dart';
import 'package:demiand_ai/features/devices/domain/repositories/device_repository.dart';
import 'package:demiand_ai/features/recipes/domain/entities/recipe.dart';
import 'package:fpdart/fpdart.dart';
import 'package:uuid/uuid.dart';

/// Implementation of CookingModeRepository
class CookingModeRepositoryImpl implements CookingModeRepository {
  /// Creates a CookingModeRepositoryImpl
  CookingModeRepositoryImpl({
    required DeviceRepository deviceRepository,
  }) : _deviceRepository = deviceRepository;

  final DeviceRepository _deviceRepository;
  final _uuid = const Uuid();

  // In-memory storage for sessions
  final Map<String, CookingSession> _sessions = {};
  final Map<String, StreamController<CookingSession>> _sessionControllers = {};
  final Map<String, StreamController<List<CookingTimer>>> _timerControllers = {};
  final Map<String, Timer> _timerUpdaters = {};

  @override
  Future<Either<Failure, CookingSession>> startSession({
    required Recipe recipe,
    int? servings,
    List<Device>? devices,
  }) async {
    try {
      final sessionId = _uuid.v4();
      final connectedDevices = devices
              ?.map((d) => ConnectedCookingDevice(
                    device: d,
                    connectionStatus: d.isOnline
                        ? DeviceConnectionStatus.connected
                        : DeviceConnectionStatus.disconnected,
                  ))
              .toList() ??
          [];

      final session = CookingSession(
        id: sessionId,
        recipe: recipe,
        currentStepIndex: 0,
        status: CookingSessionStatus.inProgress,
        connectedDevices: connectedDevices,
        startedAt: DateTime.now(),
        servings: servings ?? recipe.servings,
      );

      _sessions[sessionId] = session;
      _notifySession(session);

      return Right(session);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, CookingSession>> getSession(String sessionId) async {
    final session = _sessions[sessionId];
    if (session == null) {
      return const Left(NotFoundFailure('Session not found'));
    }
    return Right(session);
  }

  @override
  Future<Either<Failure, List<CookingSession>>> getActiveSessions() async {
    final active = _sessions.values
        .where((s) => s.isActive)
        .toList();
    return Right(active);
  }

  @override
  Future<Either<Failure, CookingSession>> updateSession(
    CookingSession session,
  ) async {
    _sessions[session.id] = session;
    _notifySession(session);
    return Right(session);
  }

  @override
  Future<Either<Failure, CookingSession>> nextStep(String sessionId) async {
    final session = _sessions[sessionId];
    if (session == null) {
      return const Left(NotFoundFailure('Session not found'));
    }

    if (session.isLastStep) {
      return completeSession(sessionId);
    }

    final updated = session.copyWith(
      currentStepIndex: session.currentStepIndex + 1,
    );
    _sessions[sessionId] = updated;
    _notifySession(updated);

    return Right(updated);
  }

  @override
  Future<Either<Failure, CookingSession>> previousStep(String sessionId) async {
    final session = _sessions[sessionId];
    if (session == null) {
      return const Left(NotFoundFailure('Session not found'));
    }

    if (session.isFirstStep) {
      return Right(session);
    }

    final updated = session.copyWith(
      currentStepIndex: session.currentStepIndex - 1,
    );
    _sessions[sessionId] = updated;
    _notifySession(updated);

    return Right(updated);
  }

  @override
  Future<Either<Failure, CookingSession>> goToStep(
    String sessionId,
    int stepIndex,
  ) async {
    final session = _sessions[sessionId];
    if (session == null) {
      return const Left(NotFoundFailure('Session not found'));
    }

    if (stepIndex < 0 || stepIndex >= session.recipe.steps.length) {
      return const Left(ValidationFailure('Invalid step index'));
    }

    final updated = session.copyWith(currentStepIndex: stepIndex);
    _sessions[sessionId] = updated;
    _notifySession(updated);

    return Right(updated);
  }

  @override
  Future<Either<Failure, CookingSession>> pauseSession(String sessionId) async {
    final session = _sessions[sessionId];
    if (session == null) {
      return const Left(NotFoundFailure('Session not found'));
    }

    final updated = session.copyWith(status: CookingSessionStatus.paused);
    _sessions[sessionId] = updated;
    _notifySession(updated);

    // Pause all timers
    final pausedTimers = session.activeTimers
        .map((t) => t.copyWith(isRunning: false))
        .toList();
    _sessions[sessionId] = updated.copyWith(activeTimers: pausedTimers);

    return Right(updated);
  }

  @override
  Future<Either<Failure, CookingSession>> resumeSession(String sessionId) async {
    final session = _sessions[sessionId];
    if (session == null) {
      return const Left(NotFoundFailure('Session not found'));
    }

    final updated = session.copyWith(status: CookingSessionStatus.inProgress);
    _sessions[sessionId] = updated;
    _notifySession(updated);

    return Right(updated);
  }

  @override
  Future<Either<Failure, CookingSession>> completeSession(
    String sessionId,
  ) async {
    final session = _sessions[sessionId];
    if (session == null) {
      return const Left(NotFoundFailure('Session not found'));
    }

    final updated = session.copyWith(
      status: CookingSessionStatus.completed,
      completedAt: DateTime.now(),
    );
    _sessions[sessionId] = updated;
    _notifySession(updated);

    // Stop timer updates
    _timerUpdaters[sessionId]?.cancel();
    _timerUpdaters.remove(sessionId);

    return Right(updated);
  }

  @override
  Future<Either<Failure, void>> cancelSession(String sessionId) async {
    final session = _sessions[sessionId];
    if (session == null) {
      return const Left(NotFoundFailure('Session not found'));
    }

    final updated = session.copyWith(status: CookingSessionStatus.cancelled);
    _sessions[sessionId] = updated;
    _notifySession(updated);

    // Stop timer updates
    _timerUpdaters[sessionId]?.cancel();
    _timerUpdaters.remove(sessionId);

    return const Right(null);
  }

  @override
  Future<Either<Failure, CookingSession>> connectDevice({
    required String sessionId,
    required Device device,
  }) async {
    final session = _sessions[sessionId];
    if (session == null) {
      return const Left(NotFoundFailure('Session not found'));
    }

    final connectedDevice = ConnectedCookingDevice(
      device: device,
      connectionStatus: device.isOnline
          ? DeviceConnectionStatus.connected
          : DeviceConnectionStatus.connecting,
    );

    final updated = session.copyWith(
      connectedDevices: [...session.connectedDevices, connectedDevice],
    );
    _sessions[sessionId] = updated;
    _notifySession(updated);

    return Right(updated);
  }

  @override
  Future<Either<Failure, CookingSession>> disconnectDevice({
    required String sessionId,
    required String deviceId,
  }) async {
    final session = _sessions[sessionId];
    if (session == null) {
      return const Left(NotFoundFailure('Session not found'));
    }

    final updated = session.copyWith(
      connectedDevices: session.connectedDevices
          .where((d) => d.device.id != deviceId)
          .toList(),
    );
    _sessions[sessionId] = updated;
    _notifySession(updated);

    return Right(updated);
  }

  @override
  Future<Either<Failure, void>> sendDeviceCommand({
    required String sessionId,
    required String deviceId,
    required String command,
    Map<String, dynamic>? parameters,
  }) async {
    try {
      final deviceCommand = DeviceCommand(
        deviceId: deviceId,
        type: DeviceCommandType.custom,
        parameters: {
          'command': command,
          ...?parameters,
        },
      );

      final result = await _deviceRepository.sendCommand(deviceCommand);
      return result.fold(
        (failure) => Left(failure),
        (_) => const Right(null),
      );
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> executeStepDeviceAction(
    String sessionId,
  ) async {
    final session = _sessions[sessionId];
    if (session == null) {
      return const Left(NotFoundFailure('Session not found'));
    }

    final deviceAction = session.currentStep.deviceAction;
    if (deviceAction == null) {
      return const Right(null);
    }

    final connectedDevice = session.getDeviceForCurrentStep();
    if (connectedDevice == null) {
      return const Left(ValidationFailure('No compatible device connected'));
    }

    return sendDeviceCommand(
      sessionId: sessionId,
      deviceId: connectedDevice.device.id,
      command: deviceAction.action,
      parameters: {
        if (deviceAction.temperature != null)
          'temperature': deviceAction.temperature,
        if (deviceAction.duration != null) 'duration': deviceAction.duration,
        ...?deviceAction.parameters,
      },
    );
  }

  @override
  Future<Either<Failure, CookingTimer>> startTimer({
    required String sessionId,
    required String label,
    required int durationSeconds,
    int? stepIndex,
    String? deviceId,
  }) async {
    final session = _sessions[sessionId];
    if (session == null) {
      return const Left(NotFoundFailure('Session not found'));
    }

    final timer = CookingTimer(
      id: _uuid.v4(),
      label: label,
      totalSeconds: durationSeconds,
      remainingSeconds: durationSeconds,
      stepIndex: stepIndex ?? session.currentStepIndex,
      deviceId: deviceId,
    );

    final updated = session.copyWith(
      activeTimers: [...session.activeTimers, timer],
    );
    _sessions[sessionId] = updated;
    _notifySession(updated);
    _notifyTimers(sessionId, updated.activeTimers);

    // Start timer updater if not already running
    _startTimerUpdater(sessionId);

    return Right(timer);
  }

  void _startTimerUpdater(String sessionId) {
    if (_timerUpdaters.containsKey(sessionId)) return;

    _timerUpdaters[sessionId] = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _updateTimers(sessionId),
    );
  }

  void _updateTimers(String sessionId) {
    final session = _sessions[sessionId];
    if (session == null || !session.isActive) {
      _timerUpdaters[sessionId]?.cancel();
      _timerUpdaters.remove(sessionId);
      return;
    }

    final updatedTimers = session.activeTimers.map((timer) {
      if (!timer.isRunning || timer.isComplete) return timer;
      return timer.copyWith(
        remainingSeconds: (timer.remainingSeconds - 1).clamp(0, timer.totalSeconds),
      );
    }).toList();

    final updated = session.copyWith(activeTimers: updatedTimers);
    _sessions[sessionId] = updated;
    _notifyTimers(sessionId, updatedTimers);
  }

  @override
  Future<Either<Failure, CookingTimer>> pauseTimer({
    required String sessionId,
    required String timerId,
  }) async {
    final session = _sessions[sessionId];
    if (session == null) {
      return const Left(NotFoundFailure('Session not found'));
    }

    final timerIndex = session.activeTimers.indexWhere((t) => t.id == timerId);
    if (timerIndex == -1) {
      return const Left(NotFoundFailure('Timer not found'));
    }

    final updatedTimer = session.activeTimers[timerIndex].copyWith(
      isRunning: false,
    );
    final updatedTimers = List<CookingTimer>.from(session.activeTimers)
      ..[timerIndex] = updatedTimer;

    final updated = session.copyWith(activeTimers: updatedTimers);
    _sessions[sessionId] = updated;
    _notifyTimers(sessionId, updatedTimers);

    return Right(updatedTimer);
  }

  @override
  Future<Either<Failure, CookingTimer>> resumeTimer({
    required String sessionId,
    required String timerId,
  }) async {
    final session = _sessions[sessionId];
    if (session == null) {
      return const Left(NotFoundFailure('Session not found'));
    }

    final timerIndex = session.activeTimers.indexWhere((t) => t.id == timerId);
    if (timerIndex == -1) {
      return const Left(NotFoundFailure('Timer not found'));
    }

    final updatedTimer = session.activeTimers[timerIndex].copyWith(
      isRunning: true,
    );
    final updatedTimers = List<CookingTimer>.from(session.activeTimers)
      ..[timerIndex] = updatedTimer;

    final updated = session.copyWith(activeTimers: updatedTimers);
    _sessions[sessionId] = updated;
    _notifyTimers(sessionId, updatedTimers);

    _startTimerUpdater(sessionId);

    return Right(updatedTimer);
  }

  @override
  Future<Either<Failure, void>> cancelTimer({
    required String sessionId,
    required String timerId,
  }) async {
    final session = _sessions[sessionId];
    if (session == null) {
      return const Left(NotFoundFailure('Session not found'));
    }

    final updatedTimers = session.activeTimers
        .where((t) => t.id != timerId)
        .toList();

    final updated = session.copyWith(activeTimers: updatedTimers);
    _sessions[sessionId] = updated;
    _notifyTimers(sessionId, updatedTimers);

    return const Right(null);
  }

  @override
  Stream<CookingSession> subscribeToSession(String sessionId) {
    _sessionControllers[sessionId] ??= StreamController<CookingSession>.broadcast();
    return _sessionControllers[sessionId]!.stream;
  }

  @override
  Stream<List<CookingTimer>> subscribeToTimers(String sessionId) {
    _timerControllers[sessionId] ??= StreamController<List<CookingTimer>>.broadcast();
    return _timerControllers[sessionId]!.stream;
  }

  void _notifySession(CookingSession session) {
    _sessionControllers[session.id]?.add(session);
  }

  void _notifyTimers(String sessionId, List<CookingTimer> timers) {
    _timerControllers[sessionId]?.add(timers);
  }

  @override
  Future<Either<Failure, CookingSession>> addNote({
    required String sessionId,
    required String note,
  }) async {
    final session = _sessions[sessionId];
    if (session == null) {
      return const Left(NotFoundFailure('Session not found'));
    }

    final existingNotes = session.notes ?? '';
    final newNotes = existingNotes.isEmpty
        ? note
        : '$existingNotes\n$note';

    final updated = session.copyWith(notes: newNotes);
    _sessions[sessionId] = updated;
    _notifySession(updated);

    return Right(updated);
  }

  @override
  Future<Either<Failure, List<Device>>> getCompatibleDevices(
    Recipe recipe,
  ) async {
    // Get all devices
    final devicesResult = await _deviceRepository.getDevices();
    return devicesResult.fold(
      (failure) => Left(failure),
      (devices) {
        // Find device types needed by recipe
        final neededTypes = <String>{};
        for (final step in recipe.steps) {
          if (step.deviceAction != null) {
            neededTypes.add(step.deviceAction!.deviceType.toLowerCase());
          }
        }

        if (neededTypes.isEmpty) {
          return Right(devices);
        }

        // Filter compatible devices
        final compatible = devices.where((device) {
          return neededTypes.contains(device.type.name.toLowerCase());
        }).toList();

        return Right(compatible);
      },
    );
  }

  @override
  Future<Either<Failure, List<CookingSession>>> getCookingHistory({
    int limit = 20,
    int offset = 0,
  }) async {
    final completed = _sessions.values
        .where((s) =>
            s.status == CookingSessionStatus.completed ||
            s.status == CookingSessionStatus.cancelled)
        .toList()
      ..sort((a, b) => (b.completedAt ?? b.startedAt ?? DateTime.now())
          .compareTo(a.completedAt ?? a.startedAt ?? DateTime.now()));

    final paginated = completed.skip(offset).take(limit).toList();
    return Right(paginated);
  }
}
