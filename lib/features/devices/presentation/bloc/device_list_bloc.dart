import 'dart:async';

import 'package:demiand_ai/features/devices/domain/entities/device.dart';
import 'package:demiand_ai/features/devices/domain/entities/device_event.dart';
import 'package:demiand_ai/features/devices/domain/usecases/get_devices_usecase.dart';
import 'package:demiand_ai/features/devices/domain/usecases/register_device_usecase.dart';
import 'package:demiand_ai/features/devices/domain/usecases/remove_device_usecase.dart';
import 'package:demiand_ai/features/devices/domain/usecases/scan_devices_usecase.dart';
import 'package:demiand_ai/features/devices/domain/usecases/subscribe_to_device_events_usecase.dart';
import 'package:demiand_ai/features/devices/presentation/bloc/device_list_event.dart';
import 'package:demiand_ai/features/devices/presentation/bloc/device_list_state.dart';
import 'package:demiand_ai/shared/domain/usecases/usecase.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// BLoC for managing device list
class DeviceListBloc extends Bloc<DeviceListEvent, DeviceListState> {
  /// Creates a DeviceListBloc
  DeviceListBloc({
    required GetDevicesUseCase getDevicesUseCase,
    required ScanDevicesUseCase scanDevicesUseCase,
    required RegisterDeviceUseCase registerDeviceUseCase,
    required RemoveDeviceUseCase removeDeviceUseCase,
    required SubscribeToDeviceEventsUseCase subscribeToEventsUseCase,
  })  : _getDevicesUseCase = getDevicesUseCase,
        _scanDevicesUseCase = scanDevicesUseCase,
        _registerDeviceUseCase = registerDeviceUseCase,
        _removeDeviceUseCase = removeDeviceUseCase,
        _subscribeToEventsUseCase = subscribeToEventsUseCase,
        super(const DeviceListState.initial()) {
    on<DeviceListLoadRequested>(_onLoadRequested);
    on<DeviceListRefreshRequested>(_onRefreshRequested);
    on<DeviceListScanRequested>(_onScanRequested);
    on<DeviceListScanStopped>(_onScanStopped);
    on<DeviceListRegisterRequested>(_onRegisterRequested);
    on<DeviceListRemoveRequested>(_onRemoveRequested);
    on<DeviceListFilterChanged>(_onFilterChanged);
    on<DeviceListEventReceived>(_onEventReceived);
    on<DeviceListSubscribeRequested>(_onSubscribeRequested);
    on<DeviceListUnsubscribeRequested>(_onUnsubscribeRequested);
  }

  final GetDevicesUseCase _getDevicesUseCase;
  final ScanDevicesUseCase _scanDevicesUseCase;
  final RegisterDeviceUseCase _registerDeviceUseCase;
  final RemoveDeviceUseCase _removeDeviceUseCase;
  final SubscribeToDeviceEventsUseCase _subscribeToEventsUseCase;

  StreamSubscription<DeviceEvent>? _eventSubscription;

  Future<void> _onLoadRequested(
    DeviceListLoadRequested event,
    Emitter<DeviceListState> emit,
  ) async {
    emit(state.copyWith(status: DeviceListStatus.loading));

    final result = await _getDevicesUseCase(const NoParams());

    result.fold(
      (failure) => emit(state.copyWith(
        status: DeviceListStatus.error,
        errorMessage: failure.message,
      )),
      (devices) => emit(state.copyWith(
        status: DeviceListStatus.loaded,
        devices: devices,
      )),
    );
  }

  Future<void> _onRefreshRequested(
    DeviceListRefreshRequested event,
    Emitter<DeviceListState> emit,
  ) async {
    final result = await _getDevicesUseCase(const NoParams());

    result.fold(
      (failure) => emit(state.copyWith(
        status: DeviceListStatus.error,
        errorMessage: failure.message,
      )),
      (devices) => emit(state.copyWith(
        status: DeviceListStatus.loaded,
        devices: devices,
      )),
    );
  }

  Future<void> _onScanRequested(
    DeviceListScanRequested event,
    Emitter<DeviceListState> emit,
  ) async {
    emit(state.copyWith(
      status: DeviceListStatus.scanning,
      isScanning: true,
    ));

    final result = await _scanDevicesUseCase(const NoParams());

    result.fold(
      (failure) => emit(state.copyWith(
        status: DeviceListStatus.loaded,
        isScanning: false,
        errorMessage: failure.message,
      )),
      (discoveredDevices) => emit(state.copyWith(
        status: DeviceListStatus.loaded,
        isScanning: false,
        discoveredDevices: discoveredDevices,
      )),
    );
  }

  void _onScanStopped(
    DeviceListScanStopped event,
    Emitter<DeviceListState> emit,
  ) {
    emit(state.copyWith(
      isScanning: false,
      discoveredDevices: [],
    ));
  }

  Future<void> _onRegisterRequested(
    DeviceListRegisterRequested event,
    Emitter<DeviceListState> emit,
  ) async {
    final result = await _registerDeviceUseCase(RegisterDeviceParams(
      pairingCode: event.pairingCode,
      name: event.name,
    ));

    result.fold(
      (failure) => emit(state.copyWith(
        errorMessage: failure.message,
      )),
      (newDevice) {
        final updatedDevices = List<Device>.from(state.devices)..add(newDevice);
        emit(state.copyWith(
          devices: updatedDevices,
          discoveredDevices: state.discoveredDevices
              .where((d) => d.pairingCode != event.pairingCode)
              .toList(),
        ));
      },
    );
  }

  Future<void> _onRemoveRequested(
    DeviceListRemoveRequested event,
    Emitter<DeviceListState> emit,
  ) async {
    final result = await _removeDeviceUseCase(event.deviceId);

    result.fold(
      (failure) => emit(state.copyWith(
        errorMessage: failure.message,
      )),
      (_) {
        final updatedDevices = state.devices
            .where((d) => d.id != event.deviceId)
            .toList();
        emit(state.copyWith(devices: updatedDevices));
      },
    );
  }

  void _onFilterChanged(
    DeviceListFilterChanged event,
    Emitter<DeviceListState> emit,
  ) {
    if (event.clearFilters) {
      emit(state.copyWith(clearFilters: true));
    } else {
      emit(state.copyWith(
        filterType: event.type,
        filterStatus: event.status,
      ));
    }
  }

  void _onEventReceived(
    DeviceListEventReceived event,
    Emitter<DeviceListState> emit,
  ) {
    final deviceEvent = event.event;
    final deviceIndex =
        state.devices.indexWhere((d) => d.id == deviceEvent.deviceId);

    if (deviceIndex == -1) return;

    final device = state.devices[deviceIndex];
    Device updatedDevice;

    switch (deviceEvent.type) {
      case DeviceEventType.connected:
        updatedDevice = device.copyWith(status: DeviceStatus.online);
      case DeviceEventType.disconnected:
        updatedDevice = device.copyWith(status: DeviceStatus.offline);
      case DeviceEventType.stateChanged:
        // Update device state from event data
        final newState = device.currentState?.copyWith(
          isActive: deviceEvent.data['isActive'] as bool?,
          currentTemperature:
              (deviceEvent.data['currentTemperature'] as num?)?.toDouble(),
          targetTemperature:
              (deviceEvent.data['targetTemperature'] as num?)?.toDouble(),
          currentMode: deviceEvent.data['currentMode'] as String?,
          timerRemaining: deviceEvent.data['timerRemaining'] as int?,
          timerTotal: deviceEvent.data['timerTotal'] as int?,
          progress: (deviceEvent.data['progress'] as num?)?.toDouble(),
        );
        updatedDevice = device.copyWith(currentState: newState);
      case DeviceEventType.error:
        updatedDevice = device.copyWith(
          status: DeviceStatus.error,
          currentState: device.currentState?.copyWith(
            errorMessage: deviceEvent.message,
          ),
        );
      default:
        return; // No update needed
    }

    final updatedDevices = List<Device>.from(state.devices);
    updatedDevices[deviceIndex] = updatedDevice;
    emit(state.copyWith(devices: updatedDevices));
  }

  Future<void> _onSubscribeRequested(
    DeviceListSubscribeRequested event,
    Emitter<DeviceListState> emit,
  ) async {
    await _eventSubscription?.cancel();
    _eventSubscription = _subscribeToEventsUseCase.callAll().listen((event) {
      add(DeviceListEventReceived(event));
    });
  }

  void _onUnsubscribeRequested(
    DeviceListUnsubscribeRequested event,
    Emitter<DeviceListState> emit,
  ) {
    _eventSubscription?.cancel();
    _eventSubscription = null;
  }

  @override
  Future<void> close() {
    _eventSubscription?.cancel();
    return super.close();
  }
}
