import 'dart:async';

import 'package:demiand_ai/features/cooking_mode/domain/entities/cooking_session.dart';
import 'package:demiand_ai/features/cooking_mode/domain/usecases/cooking_session_usecases.dart';
import 'package:demiand_ai/features/devices/domain/entities/device.dart';
import 'package:demiand_ai/features/recipes/domain/entities/recipe.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'cooking_mode_state.dart';

/// Cubit for managing cooking mode
class CookingModeCubit extends Cubit<CookingModeState> {
  /// Creates a CookingModeCubit
  CookingModeCubit({
    required StartCookingSessionUseCase startSession,
    required GetCookingSessionUseCase getSession,
    required NavigateStepUseCase navigateStep,
    required ControlSessionUseCase controlSession,
    required ManageDeviceConnectionUseCase manageDevice,
    required SendDeviceCommandUseCase sendCommand,
    required ManageTimerUseCase manageTimer,
    required SubscribeToCookingUpdatesUseCase subscribe,
  })  : _startSession = startSession,
        _getSession = getSession,
        _navigateStep = navigateStep,
        _controlSession = controlSession,
        _manageDevice = manageDevice,
        _sendCommand = sendCommand,
        _manageTimer = manageTimer,
        _subscribe = subscribe,
        super(const CookingModeInitial());

  final StartCookingSessionUseCase _startSession;
  final GetCookingSessionUseCase _getSession;
  final NavigateStepUseCase _navigateStep;
  final ControlSessionUseCase _controlSession;
  final ManageDeviceConnectionUseCase _manageDevice;
  final SendDeviceCommandUseCase _sendCommand;
  final ManageTimerUseCase _manageTimer;
  final SubscribeToCookingUpdatesUseCase _subscribe;

  StreamSubscription<CookingSession>? _sessionSubscription;
  StreamSubscription<List<CookingTimer>>? _timerSubscription;

  /// Starts a new cooking session
  Future<void> startCooking({
    required Recipe recipe,
    int? servings,
    List<Device>? devices,
  }) async {
    emit(const CookingModeLoading());

    // Get compatible devices
    final compatibleResult = await _manageDevice.getCompatible(recipe);
    final availableDevices = compatibleResult.fold(
      (_) => <Device>[],
      (devices) => devices,
    );

    final result = await _startSession(
      recipe: recipe,
      servings: servings,
      devices: devices,
    );

    result.fold(
      (failure) => emit(CookingModeError(message: failure.message)),
      (session) {
        _subscribeToSession(session.id);
        emit(CookingModeActive(
          session: session,
          availableDevices: availableDevices,
        ));
      },
    );
  }

  /// Loads an existing session
  Future<void> loadSession(String sessionId) async {
    emit(const CookingModeLoading());

    final result = await _getSession(sessionId);

    result.fold(
      (failure) => emit(CookingModeError(message: failure.message)),
      (session) {
        _subscribeToSession(session.id);
        emit(CookingModeActive(session: session));
      },
    );
  }

  void _subscribeToSession(String sessionId) {
    _sessionSubscription?.cancel();
    _timerSubscription?.cancel();

    _sessionSubscription = _subscribe.session(sessionId).listen((session) {
      final currentState = state;
      if (currentState is CookingModeActive) {
        if (session.status == CookingSessionStatus.completed) {
          emit(CookingModeCompleted(session: session));
        } else {
          emit(currentState.copyWith(session: session));
        }
      }
    });

    _timerSubscription = _subscribe.timers(sessionId).listen((timers) {
      final currentState = state;
      if (currentState is CookingModeActive) {
        final updatedSession = currentState.session.copyWith(
          activeTimers: timers,
        );
        emit(currentState.copyWith(session: updatedSession));
      }
    });
  }

  /// Goes to next step
  Future<void> nextStep() async {
    final currentState = state;
    if (currentState is! CookingModeActive) return;

    final result = await _navigateStep.next(currentState.session.id);

    result.fold(
      (failure) => emit(currentState.copyWith(message: failure.message)),
      (session) {
        if (session.status == CookingSessionStatus.completed) {
          emit(CookingModeCompleted(session: session));
        }
      },
    );
  }

  /// Goes to previous step
  Future<void> previousStep() async {
    final currentState = state;
    if (currentState is! CookingModeActive) return;

    final result = await _navigateStep.previous(currentState.session.id);

    result.fold(
      (failure) => emit(currentState.copyWith(message: failure.message)),
      (_) {},
    );
  }

  /// Goes to specific step
  Future<void> goToStep(int stepIndex) async {
    final currentState = state;
    if (currentState is! CookingModeActive) return;

    final result = await _navigateStep.goTo(
      currentState.session.id,
      stepIndex,
    );

    result.fold(
      (failure) => emit(currentState.copyWith(message: failure.message)),
      (_) {},
    );
  }

  /// Pauses the session
  Future<void> pauseSession() async {
    final currentState = state;
    if (currentState is! CookingModeActive) return;

    final result = await _controlSession.pause(currentState.session.id);

    result.fold(
      (failure) => emit(currentState.copyWith(message: failure.message)),
      (_) {},
    );
  }

  /// Resumes the session
  Future<void> resumeSession() async {
    final currentState = state;
    if (currentState is! CookingModeActive) return;

    final result = await _controlSession.resume(currentState.session.id);

    result.fold(
      (failure) => emit(currentState.copyWith(message: failure.message)),
      (_) {},
    );
  }

  /// Completes the session
  Future<void> completeSession() async {
    final currentState = state;
    if (currentState is! CookingModeActive) return;

    final result = await _controlSession.complete(currentState.session.id);

    result.fold(
      (failure) => emit(currentState.copyWith(message: failure.message)),
      (session) => emit(CookingModeCompleted(session: session)),
    );
  }

  /// Cancels the session
  Future<void> cancelSession() async {
    final currentState = state;
    if (currentState is! CookingModeActive) return;

    final result = await _controlSession.cancel(currentState.session.id);

    result.fold(
      (failure) => emit(currentState.copyWith(message: failure.message)),
      (_) => emit(const CookingModeInitial()),
    );
  }

  /// Connects a device
  Future<void> connectDevice(Device device) async {
    final currentState = state;
    if (currentState is! CookingModeActive) return;

    final result = await _manageDevice.connect(
      sessionId: currentState.session.id,
      device: device,
    );

    result.fold(
      (failure) => emit(currentState.copyWith(message: failure.message)),
      (_) {},
    );
  }

  /// Disconnects a device
  Future<void> disconnectDevice(String deviceId) async {
    final currentState = state;
    if (currentState is! CookingModeActive) return;

    final result = await _manageDevice.disconnect(
      sessionId: currentState.session.id,
      deviceId: deviceId,
    );

    result.fold(
      (failure) => emit(currentState.copyWith(message: failure.message)),
      (_) {},
    );
  }

  /// Executes device action for current step
  Future<void> executeStepAction() async {
    final currentState = state;
    if (currentState is! CookingModeActive) return;

    emit(currentState.copyWith(isExecutingAction: true));

    final result = await _sendCommand.executeStepAction(
      currentState.session.id,
    );

    result.fold(
      (failure) => emit(currentState.copyWith(
        isExecutingAction: false,
        message: failure.message,
      )),
      (_) => emit(currentState.copyWith(
        isExecutingAction: false,
        message: 'Device action executed',
      )),
    );
  }

  /// Starts a timer
  Future<void> startTimer({
    required String label,
    required int durationSeconds,
  }) async {
    final currentState = state;
    if (currentState is! CookingModeActive) return;

    final result = await _manageTimer.start(
      sessionId: currentState.session.id,
      label: label,
      durationSeconds: durationSeconds,
    );

    result.fold(
      (failure) => emit(currentState.copyWith(message: failure.message)),
      (_) {},
    );
  }

  /// Pauses a timer
  Future<void> pauseTimer(String timerId) async {
    final currentState = state;
    if (currentState is! CookingModeActive) return;

    await _manageTimer.pause(
      sessionId: currentState.session.id,
      timerId: timerId,
    );
  }

  /// Resumes a timer
  Future<void> resumeTimer(String timerId) async {
    final currentState = state;
    if (currentState is! CookingModeActive) return;

    await _manageTimer.resume(
      sessionId: currentState.session.id,
      timerId: timerId,
    );
  }

  /// Cancels a timer
  Future<void> cancelTimer(String timerId) async {
    final currentState = state;
    if (currentState is! CookingModeActive) return;

    await _manageTimer.cancel(
      sessionId: currentState.session.id,
      timerId: timerId,
    );
  }

  @override
  Future<void> close() {
    _sessionSubscription?.cancel();
    _timerSubscription?.cancel();
    return super.close();
  }
}
