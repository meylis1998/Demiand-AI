import 'dart:async';

import 'package:demiand_ai/features/devices/domain/entities/device.dart';
import 'package:demiand_ai/features/devices/domain/entities/device_command.dart';
import 'package:demiand_ai/features/devices/domain/entities/device_event.dart';
import 'package:demiand_ai/features/devices/domain/usecases/get_device_by_id_usecase.dart';
import 'package:demiand_ai/features/devices/domain/usecases/get_presets_usecase.dart';
import 'package:demiand_ai/features/devices/domain/usecases/get_usage_stats_usecase.dart';
import 'package:demiand_ai/features/devices/domain/usecases/send_command_usecase.dart';
import 'package:demiand_ai/features/devices/domain/usecases/subscribe_to_device_events_usecase.dart';
import 'package:demiand_ai/features/devices/domain/usecases/update_device_usecase.dart';
import 'package:demiand_ai/features/devices/presentation/cubit/device_control_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Cubit for controlling a single device
class DeviceControlCubit extends Cubit<DeviceControlState> {
  /// Creates a DeviceControlCubit
  DeviceControlCubit({
    required GetDeviceByIdUseCase getDeviceByIdUseCase,
    required SendCommandUseCase sendCommandUseCase,
    required GetPresetsUseCase getPresetsUseCase,
    required GetUsageStatsUseCase getUsageStatsUseCase,
    required UpdateDeviceUseCase updateDeviceUseCase,
    required SubscribeToDeviceEventsUseCase subscribeToEventsUseCase,
  })  : _getDeviceByIdUseCase = getDeviceByIdUseCase,
        _sendCommandUseCase = sendCommandUseCase,
        _getPresetsUseCase = getPresetsUseCase,
        _getUsageStatsUseCase = getUsageStatsUseCase,
        _updateDeviceUseCase = updateDeviceUseCase,
        _subscribeToEventsUseCase = subscribeToEventsUseCase,
        super(const DeviceControlState.initial());

  final GetDeviceByIdUseCase _getDeviceByIdUseCase;
  final SendCommandUseCase _sendCommandUseCase;
  final GetPresetsUseCase _getPresetsUseCase;
  final GetUsageStatsUseCase _getUsageStatsUseCase;
  final UpdateDeviceUseCase _updateDeviceUseCase;
  final SubscribeToDeviceEventsUseCase _subscribeToEventsUseCase;

  StreamSubscription<DeviceEvent>? _eventSubscription;

  /// Loads device details
  Future<void> loadDevice(String deviceId) async {
    emit(state.copyWith(status: DeviceControlStatus.loading));

    final result = await _getDeviceByIdUseCase(deviceId);

    await result.fold(
      (failure) async {
        emit(state.copyWith(
          status: DeviceControlStatus.error,
          errorMessage: failure.message,
        ));
      },
      (device) async {
        emit(state.copyWith(
          status: DeviceControlStatus.loaded,
          device: device,
        ));

        // Subscribe to events and load additional data
        _subscribeToEvents(deviceId);
        await Future.wait([
          _loadPresets(device.type),
          _loadUsageStats(deviceId),
        ]);
      },
    );
  }

  /// Sends a power on command
  Future<void> powerOn() async {
    if (state.device == null) return;
    await _sendDeviceCommand(DeviceCommandType.powerOn);
  }

  /// Sends a power off command
  Future<void> powerOff() async {
    if (state.device == null) return;
    await _sendDeviceCommand(DeviceCommandType.powerOff);
  }

  /// Sets the target temperature
  Future<void> setTemperature(double temperature) async {
    if (state.device == null) return;
    await _sendDeviceCommand(
      DeviceCommandType.setTemperature,
      parameters: {'temperature': temperature},
    );
  }

  /// Sets the cooking mode
  Future<void> setMode(String mode) async {
    if (state.device == null) return;
    await _sendDeviceCommand(
      DeviceCommandType.setMode,
      parameters: {'mode': mode},
    );
  }

  /// Starts a timer
  Future<void> startTimer(int durationSeconds) async {
    if (state.device == null) return;
    await _sendDeviceCommand(
      DeviceCommandType.startTimer,
      parameters: {'duration': durationSeconds},
    );
  }

  /// Stops the timer
  Future<void> stopTimer() async {
    if (state.device == null) return;
    await _sendDeviceCommand(DeviceCommandType.stopTimer);
  }

  /// Pauses the current operation
  Future<void> pause() async {
    if (state.device == null) return;
    await _sendDeviceCommand(DeviceCommandType.pause);
  }

  /// Resumes the current operation
  Future<void> resume() async {
    if (state.device == null) return;
    await _sendDeviceCommand(DeviceCommandType.resume);
  }

  /// Starts a preset program
  Future<void> startPreset(DevicePreset preset) async {
    if (state.device == null) return;
    await _sendDeviceCommand(
      DeviceCommandType.startPreset,
      parameters: {
        'presetId': preset.id,
        ...preset.parameters,
      },
    );
  }

  /// Cancels the current operation
  Future<void> cancel() async {
    if (state.device == null) return;
    await _sendDeviceCommand(DeviceCommandType.cancel);
  }

  /// Starts preheating
  Future<void> preheat(double temperature) async {
    if (state.device == null) return;
    await _sendDeviceCommand(
      DeviceCommandType.preheat,
      parameters: {'temperature': temperature},
    );
  }

  /// Updates device name
  Future<void> updateDeviceName(String name) async {
    if (state.device == null) return;

    final result = await _updateDeviceUseCase(UpdateDeviceParams(
      deviceId: state.device!.id,
      name: name,
    ));

    result.fold(
      (failure) => emit(state.copyWith(
        errorMessage: failure.message,
      )),
      (device) => emit(state.copyWith(device: device)),
    );
  }

  /// Updates device settings
  Future<void> updateSettings(Map<String, dynamic> settings) async {
    if (state.device == null) return;

    final result = await _updateDeviceUseCase(UpdateDeviceParams(
      deviceId: state.device!.id,
      settings: settings,
    ));

    result.fold(
      (failure) => emit(state.copyWith(
        errorMessage: failure.message,
      )),
      (device) => emit(state.copyWith(device: device)),
    );
  }

  Future<void> _sendDeviceCommand(
    DeviceCommandType type, {
    Map<String, dynamic> parameters = const {},
  }) async {
    if (state.device == null) return;

    final command = DeviceCommand(
      type: type,
      deviceId: state.device!.id,
      parameters: parameters,
      timestamp: DateTime.now(),
    );

    emit(state.copyWith(
      status: DeviceControlStatus.sendingCommand,
      pendingCommands: [...state.pendingCommands, command],
    ));

    final result = await _sendCommandUseCase(command);

    result.fold(
      (failure) => emit(state.copyWith(
        status: DeviceControlStatus.error,
        errorMessage: failure.message,
        pendingCommands: state.pendingCommands
            .where((c) => c != command)
            .toList(),
      )),
      (commandResult) => emit(state.copyWith(
        status: commandResult.success
            ? DeviceControlStatus.commandSuccess
            : DeviceControlStatus.error,
        lastCommandResult: commandResult,
        errorMessage: commandResult.success ? null : commandResult.message,
        pendingCommands: state.pendingCommands
            .where((c) => c != command)
            .toList(),
      )),
    );
  }

  Future<void> _loadPresets(DeviceType deviceType) async {
    final result = await _getPresetsUseCase(deviceType);

    result.fold(
      (_) {}, // Ignore preset loading errors
      (presets) => emit(state.copyWith(presets: presets)),
    );
  }

  Future<void> _loadUsageStats(String deviceId) async {
    final result = await _getUsageStatsUseCase(deviceId);

    result.fold(
      (_) {}, // Ignore stats loading errors
      (stats) => emit(state.copyWith(usageStats: stats)),
    );
  }

  void _subscribeToEvents(String deviceId) {
    _eventSubscription?.cancel();
    _eventSubscription = _subscribeToEventsUseCase(deviceId).listen((event) {
      _handleDeviceEvent(event);
    });
  }

  void _handleDeviceEvent(DeviceEvent event) {
    if (state.device == null || event.deviceId != state.device!.id) return;

    // Add to recent events
    final recentEvents = [event, ...state.recentEvents].take(20).toList();

    // Update device state based on event
    Device? updatedDevice;
    switch (event.type) {
      case DeviceEventType.connected:
        updatedDevice = state.device!.copyWith(status: DeviceStatus.online);
      case DeviceEventType.disconnected:
        updatedDevice = state.device!.copyWith(status: DeviceStatus.offline);
      case DeviceEventType.stateChanged:
        final newState = state.device!.currentState?.copyWith(
          isActive: event.data['isActive'] as bool? ?? state.device!.currentState?.isActive,
          currentTemperature:
              (event.data['currentTemperature'] as num?)?.toDouble(),
          targetTemperature:
              (event.data['targetTemperature'] as num?)?.toDouble(),
          currentMode: event.data['currentMode'] as String?,
          timerRemaining: event.data['timerRemaining'] as int?,
          timerTotal: event.data['timerTotal'] as int?,
          progress: (event.data['progress'] as num?)?.toDouble(),
        );
        updatedDevice = state.device!.copyWith(currentState: newState);
      case DeviceEventType.error:
        updatedDevice = state.device!.copyWith(
          status: DeviceStatus.error,
          currentState: state.device!.currentState?.copyWith(
            errorMessage: event.message,
          ),
        );
      default:
        break;
    }

    emit(state.copyWith(
      device: updatedDevice ?? state.device,
      recentEvents: recentEvents,
    ));
  }

  @override
  Future<void> close() {
    _eventSubscription?.cancel();
    return super.close();
  }
}
