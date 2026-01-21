import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/devices/domain/entities/device.dart';
import 'package:demiand_ai/features/devices/domain/entities/device_command.dart';
import 'package:demiand_ai/features/devices/domain/entities/device_event.dart';
import 'package:demiand_ai/features/devices/domain/usecases/get_device_by_id_usecase.dart';
import 'package:demiand_ai/features/devices/domain/usecases/get_presets_usecase.dart';
import 'package:demiand_ai/features/devices/domain/usecases/get_usage_stats_usecase.dart';
import 'package:demiand_ai/features/devices/domain/usecases/send_command_usecase.dart';
import 'package:demiand_ai/features/devices/domain/usecases/subscribe_to_device_events_usecase.dart';
import 'package:demiand_ai/features/devices/domain/usecases/update_device_usecase.dart';
import 'package:demiand_ai/features/devices/presentation/cubit/device_control_cubit.dart';
import 'package:demiand_ai/features/devices/presentation/cubit/device_control_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockGetDeviceByIdUseCase extends Mock implements GetDeviceByIdUseCase {}

class MockSendCommandUseCase extends Mock implements SendCommandUseCase {}

class MockGetPresetsUseCase extends Mock implements GetPresetsUseCase {}

class MockGetUsageStatsUseCase extends Mock implements GetUsageStatsUseCase {}

class MockUpdateDeviceUseCase extends Mock implements UpdateDeviceUseCase {}

class MockSubscribeToDeviceEventsUseCase extends Mock
    implements SubscribeToDeviceEventsUseCase {}

void main() {
  late MockGetDeviceByIdUseCase mockGetDeviceByIdUseCase;
  late MockSendCommandUseCase mockSendCommandUseCase;
  late MockGetPresetsUseCase mockGetPresetsUseCase;
  late MockGetUsageStatsUseCase mockGetUsageStatsUseCase;
  late MockUpdateDeviceUseCase mockUpdateDeviceUseCase;
  late MockSubscribeToDeviceEventsUseCase mockSubscribeToDeviceEventsUseCase;

  late StreamController<DeviceEvent> eventStreamController;

  setUp(() {
    mockGetDeviceByIdUseCase = MockGetDeviceByIdUseCase();
    mockSendCommandUseCase = MockSendCommandUseCase();
    mockGetPresetsUseCase = MockGetPresetsUseCase();
    mockGetUsageStatsUseCase = MockGetUsageStatsUseCase();
    mockUpdateDeviceUseCase = MockUpdateDeviceUseCase();
    mockSubscribeToDeviceEventsUseCase = MockSubscribeToDeviceEventsUseCase();
    eventStreamController = StreamController<DeviceEvent>.broadcast();
  });

  tearDown(() {
    eventStreamController.close();
  });

  setUpAll(() {
    registerFallbackValue(DeviceType.oven);
    registerFallbackValue(const DeviceCommand(
      type: DeviceCommandType.powerOn,
      deviceId: 'test-id',
      parameters: {},
      timestamp: null,
    ));
    registerFallbackValue(const UpdateDeviceParams(deviceId: 'test'));
  });

  DeviceControlCubit buildCubit() {
    return DeviceControlCubit(
      getDeviceByIdUseCase: mockGetDeviceByIdUseCase,
      sendCommandUseCase: mockSendCommandUseCase,
      getPresetsUseCase: mockGetPresetsUseCase,
      getUsageStatsUseCase: mockGetUsageStatsUseCase,
      updateDeviceUseCase: mockUpdateDeviceUseCase,
      subscribeToEventsUseCase: mockSubscribeToDeviceEventsUseCase,
    );
  }

  final tDevice = Device(
    id: 'device-1',
    name: 'Smart Oven',
    type: DeviceType.oven,
    status: DeviceStatus.online,
    lastConnected: DateTime(2024, 1, 1),
    firmwareVersion: '1.0.0',
    currentState: const DeviceState(
      isActive: false,
      currentTemperature: 25.0,
      targetTemperature: null,
      currentMode: null,
    ),
  );

  const tPresets = [
    DevicePreset(
      id: 'preset-1',
      name: 'Bake',
      deviceType: 'oven',
      parameters: {'temperature': 180.0},
      description: 'Standard baking',
    ),
  ];

  final tUsageStats = DeviceUsageStats(
    deviceId: 'device-1',
    totalUsageMinutes: 1000,
    usageCount: 50,
    mostUsedMode: 'bake',
    averageUsageDuration: 30.0,
    lastUsed: DateTime(2024, 1, 15),
  );

  final tCommand = DeviceCommand(
    type: DeviceCommandType.powerOn,
    deviceId: 'device-1',
    parameters: const {},
    timestamp: DateTime(2024, 1, 1),
  );

  final tCommandResult = DeviceCommandResult(
    success: true,
    command: tCommand,
    message: 'Command executed',
  );

  group('DeviceControlCubit', () {
    test('initial state is correct', () {
      when(() => mockSubscribeToDeviceEventsUseCase(any()))
          .thenAnswer((_) => eventStreamController.stream);
      expect(buildCubit().state, const DeviceControlState.initial());
    });

    group('loadDevice', () {
      blocTest<DeviceControlCubit, DeviceControlState>(
        'emits [loading, loaded] when loadDevice succeeds',
        build: () {
          when(() => mockGetDeviceByIdUseCase(any()))
              .thenAnswer((_) async => Right(tDevice));
          when(() => mockSubscribeToDeviceEventsUseCase(any()))
              .thenAnswer((_) => eventStreamController.stream);
          when(() => mockGetPresetsUseCase(any()))
              .thenAnswer((_) async => const Right(tPresets));
          when(() => mockGetUsageStatsUseCase(any()))
              .thenAnswer((_) async => Right(tUsageStats));
          return buildCubit();
        },
        act: (cubit) => cubit.loadDevice('device-1'),
        expect: () => [
          const DeviceControlState(status: DeviceControlStatus.loading),
          DeviceControlState(status: DeviceControlStatus.loaded, device: tDevice),
          // Presets and stats are loaded in parallel via Future.wait
          // so we get separate emits
          isA<DeviceControlState>()
              .having((s) => s.presets, 'presets', tPresets),
          isA<DeviceControlState>()
              .having((s) => s.usageStats, 'usageStats', tUsageStats),
        ],
        verify: (_) {
          verify(() => mockGetDeviceByIdUseCase('device-1')).called(1);
        },
      );

      blocTest<DeviceControlCubit, DeviceControlState>(
        'emits [loading, error] when loadDevice fails',
        build: () {
          when(() => mockGetDeviceByIdUseCase(any())).thenAnswer(
              (_) async => const Left(ServerFailure('Device not found')));
          return buildCubit();
        },
        act: (cubit) => cubit.loadDevice('device-1'),
        expect: () => [
          const DeviceControlState(status: DeviceControlStatus.loading),
          const DeviceControlState(
            status: DeviceControlStatus.error,
            errorMessage: 'Device not found',
          ),
        ],
      );
    });

    group('powerOn', () {
      blocTest<DeviceControlCubit, DeviceControlState>(
        'does nothing when device is null',
        build: () => buildCubit(),
        act: (cubit) => cubit.powerOn(),
        expect: () => [],
      );

      blocTest<DeviceControlCubit, DeviceControlState>(
        'sends power on command successfully',
        build: () {
          when(() => mockSendCommandUseCase(any()))
              .thenAnswer((_) async => Right(tCommandResult));
          return buildCubit();
        },
        seed: () =>
            DeviceControlState(status: DeviceControlStatus.loaded, device: tDevice),
        act: (cubit) => cubit.powerOn(),
        expect: () => [
          isA<DeviceControlState>()
              .having((s) => s.status, 'status', DeviceControlStatus.sendingCommand)
              .having((s) => s.pendingCommands.length, 'pendingCommands', 1),
          isA<DeviceControlState>()
              .having((s) => s.status, 'status', DeviceControlStatus.commandSuccess)
              .having((s) => s.lastCommandResult, 'lastCommandResult', tCommandResult)
              .having((s) => s.pendingCommands.length, 'pendingCommands', 0),
        ],
      );

      blocTest<DeviceControlCubit, DeviceControlState>(
        'emits error when power on command fails',
        build: () {
          when(() => mockSendCommandUseCase(any())).thenAnswer(
              (_) async => const Left(ServerFailure('Command failed')));
          return buildCubit();
        },
        seed: () =>
            DeviceControlState(status: DeviceControlStatus.loaded, device: tDevice),
        act: (cubit) => cubit.powerOn(),
        expect: () => [
          isA<DeviceControlState>()
              .having((s) => s.status, 'status', DeviceControlStatus.sendingCommand),
          isA<DeviceControlState>()
              .having((s) => s.status, 'status', DeviceControlStatus.error)
              .having((s) => s.errorMessage, 'errorMessage', 'Command failed'),
        ],
      );
    });

    group('powerOff', () {
      blocTest<DeviceControlCubit, DeviceControlState>(
        'sends power off command successfully',
        build: () {
          when(() => mockSendCommandUseCase(any()))
              .thenAnswer((_) async => Right(tCommandResult));
          return buildCubit();
        },
        seed: () =>
            DeviceControlState(status: DeviceControlStatus.loaded, device: tDevice),
        act: (cubit) => cubit.powerOff(),
        expect: () => [
          isA<DeviceControlState>()
              .having((s) => s.status, 'status', DeviceControlStatus.sendingCommand),
          isA<DeviceControlState>()
              .having((s) => s.status, 'status', DeviceControlStatus.commandSuccess),
        ],
      );
    });

    group('setTemperature', () {
      blocTest<DeviceControlCubit, DeviceControlState>(
        'sends temperature command successfully',
        build: () {
          when(() => mockSendCommandUseCase(any()))
              .thenAnswer((_) async => Right(tCommandResult));
          return buildCubit();
        },
        seed: () =>
            DeviceControlState(status: DeviceControlStatus.loaded, device: tDevice),
        act: (cubit) => cubit.setTemperature(180.0),
        expect: () => [
          isA<DeviceControlState>()
              .having((s) => s.status, 'status', DeviceControlStatus.sendingCommand),
          isA<DeviceControlState>()
              .having((s) => s.status, 'status', DeviceControlStatus.commandSuccess),
        ],
      );
    });

    group('setMode', () {
      blocTest<DeviceControlCubit, DeviceControlState>(
        'sends mode command successfully',
        build: () {
          when(() => mockSendCommandUseCase(any()))
              .thenAnswer((_) async => Right(tCommandResult));
          return buildCubit();
        },
        seed: () =>
            DeviceControlState(status: DeviceControlStatus.loaded, device: tDevice),
        act: (cubit) => cubit.setMode('bake'),
        expect: () => [
          isA<DeviceControlState>()
              .having((s) => s.status, 'status', DeviceControlStatus.sendingCommand),
          isA<DeviceControlState>()
              .having((s) => s.status, 'status', DeviceControlStatus.commandSuccess),
        ],
      );
    });

    group('startTimer', () {
      blocTest<DeviceControlCubit, DeviceControlState>(
        'sends timer command successfully',
        build: () {
          when(() => mockSendCommandUseCase(any()))
              .thenAnswer((_) async => Right(tCommandResult));
          return buildCubit();
        },
        seed: () =>
            DeviceControlState(status: DeviceControlStatus.loaded, device: tDevice),
        act: (cubit) => cubit.startTimer(600),
        expect: () => [
          isA<DeviceControlState>()
              .having((s) => s.status, 'status', DeviceControlStatus.sendingCommand),
          isA<DeviceControlState>()
              .having((s) => s.status, 'status', DeviceControlStatus.commandSuccess),
        ],
      );
    });

    group('stopTimer', () {
      blocTest<DeviceControlCubit, DeviceControlState>(
        'sends stop timer command successfully',
        build: () {
          when(() => mockSendCommandUseCase(any()))
              .thenAnswer((_) async => Right(tCommandResult));
          return buildCubit();
        },
        seed: () =>
            DeviceControlState(status: DeviceControlStatus.loaded, device: tDevice),
        act: (cubit) => cubit.stopTimer(),
        expect: () => [
          isA<DeviceControlState>()
              .having((s) => s.status, 'status', DeviceControlStatus.sendingCommand),
          isA<DeviceControlState>()
              .having((s) => s.status, 'status', DeviceControlStatus.commandSuccess),
        ],
      );
    });

    group('pause', () {
      blocTest<DeviceControlCubit, DeviceControlState>(
        'sends pause command successfully',
        build: () {
          when(() => mockSendCommandUseCase(any()))
              .thenAnswer((_) async => Right(tCommandResult));
          return buildCubit();
        },
        seed: () =>
            DeviceControlState(status: DeviceControlStatus.loaded, device: tDevice),
        act: (cubit) => cubit.pause(),
        expect: () => [
          isA<DeviceControlState>()
              .having((s) => s.status, 'status', DeviceControlStatus.sendingCommand),
          isA<DeviceControlState>()
              .having((s) => s.status, 'status', DeviceControlStatus.commandSuccess),
        ],
      );
    });

    group('resume', () {
      blocTest<DeviceControlCubit, DeviceControlState>(
        'sends resume command successfully',
        build: () {
          when(() => mockSendCommandUseCase(any()))
              .thenAnswer((_) async => Right(tCommandResult));
          return buildCubit();
        },
        seed: () =>
            DeviceControlState(status: DeviceControlStatus.loaded, device: tDevice),
        act: (cubit) => cubit.resume(),
        expect: () => [
          isA<DeviceControlState>()
              .having((s) => s.status, 'status', DeviceControlStatus.sendingCommand),
          isA<DeviceControlState>()
              .having((s) => s.status, 'status', DeviceControlStatus.commandSuccess),
        ],
      );
    });

    group('startPreset', () {
      const tPreset = DevicePreset(
        id: 'preset-1',
        name: 'Bake',
        deviceType: 'oven',
        parameters: {'temperature': 180.0},
        description: 'Standard baking',
      );

      blocTest<DeviceControlCubit, DeviceControlState>(
        'sends preset command successfully',
        build: () {
          when(() => mockSendCommandUseCase(any()))
              .thenAnswer((_) async => Right(tCommandResult));
          return buildCubit();
        },
        seed: () =>
            DeviceControlState(status: DeviceControlStatus.loaded, device: tDevice),
        act: (cubit) => cubit.startPreset(tPreset),
        expect: () => [
          isA<DeviceControlState>()
              .having((s) => s.status, 'status', DeviceControlStatus.sendingCommand),
          isA<DeviceControlState>()
              .having((s) => s.status, 'status', DeviceControlStatus.commandSuccess),
        ],
      );
    });

    group('cancel', () {
      blocTest<DeviceControlCubit, DeviceControlState>(
        'sends cancel command successfully',
        build: () {
          when(() => mockSendCommandUseCase(any()))
              .thenAnswer((_) async => Right(tCommandResult));
          return buildCubit();
        },
        seed: () =>
            DeviceControlState(status: DeviceControlStatus.loaded, device: tDevice),
        act: (cubit) => cubit.cancel(),
        expect: () => [
          isA<DeviceControlState>()
              .having((s) => s.status, 'status', DeviceControlStatus.sendingCommand),
          isA<DeviceControlState>()
              .having((s) => s.status, 'status', DeviceControlStatus.commandSuccess),
        ],
      );
    });

    group('preheat', () {
      blocTest<DeviceControlCubit, DeviceControlState>(
        'sends preheat command successfully',
        build: () {
          when(() => mockSendCommandUseCase(any()))
              .thenAnswer((_) async => Right(tCommandResult));
          return buildCubit();
        },
        seed: () =>
            DeviceControlState(status: DeviceControlStatus.loaded, device: tDevice),
        act: (cubit) => cubit.preheat(200.0),
        expect: () => [
          isA<DeviceControlState>()
              .having((s) => s.status, 'status', DeviceControlStatus.sendingCommand),
          isA<DeviceControlState>()
              .having((s) => s.status, 'status', DeviceControlStatus.commandSuccess),
        ],
      );
    });

    group('updateDeviceName', () {
      blocTest<DeviceControlCubit, DeviceControlState>(
        'does nothing when device is null',
        build: () => buildCubit(),
        act: (cubit) => cubit.updateDeviceName('New Name'),
        expect: () => [],
      );

      blocTest<DeviceControlCubit, DeviceControlState>(
        'updates device name successfully',
        build: () {
          final updatedDevice = tDevice.copyWith(name: 'New Name');
          when(() => mockUpdateDeviceUseCase(any()))
              .thenAnswer((_) async => Right(updatedDevice));
          return buildCubit();
        },
        seed: () =>
            DeviceControlState(status: DeviceControlStatus.loaded, device: tDevice),
        act: (cubit) => cubit.updateDeviceName('New Name'),
        expect: () => [
          isA<DeviceControlState>()
              .having((s) => s.device?.name, 'device.name', 'New Name'),
        ],
      );

      blocTest<DeviceControlCubit, DeviceControlState>(
        'emits error when update fails',
        build: () {
          when(() => mockUpdateDeviceUseCase(any())).thenAnswer(
              (_) async => const Left(ServerFailure('Update failed')));
          return buildCubit();
        },
        seed: () =>
            DeviceControlState(status: DeviceControlStatus.loaded, device: tDevice),
        act: (cubit) => cubit.updateDeviceName('New Name'),
        expect: () => [
          isA<DeviceControlState>()
              .having((s) => s.errorMessage, 'errorMessage', 'Update failed'),
        ],
      );
    });

    group('updateSettings', () {
      blocTest<DeviceControlCubit, DeviceControlState>(
        'updates device settings successfully',
        build: () {
          final updatedDevice = tDevice.copyWith(settings: {'autoOff': true});
          when(() => mockUpdateDeviceUseCase(any()))
              .thenAnswer((_) async => Right(updatedDevice));
          return buildCubit();
        },
        seed: () =>
            DeviceControlState(status: DeviceControlStatus.loaded, device: tDevice),
        act: (cubit) => cubit.updateSettings({'autoOff': true}),
        expect: () => [
          isA<DeviceControlState>()
              .having((s) => s.device?.settings, 'device.settings', {'autoOff': true}),
        ],
      );
    });
  });

  group('DeviceControlState', () {
    test('initial state has correct properties', () {
      const state = DeviceControlState.initial();
      expect(state.status, DeviceControlStatus.initial);
      expect(state.device, isNull);
      expect(state.presets, isEmpty);
      expect(state.usageStats, isNull);
      expect(state.recentEvents, isEmpty);
      expect(state.lastCommandResult, isNull);
      expect(state.errorMessage, isNull);
      expect(state.pendingCommands, isEmpty);
    });

    test('isOnline returns true when device is online', () {
      final state = DeviceControlState(device: tDevice);
      expect(state.isOnline, true);
    });

    test('isOnline returns false when device is offline', () {
      final offlineDevice = tDevice.copyWith(status: DeviceStatus.offline);
      final state = DeviceControlState(device: offlineDevice);
      expect(state.isOnline, false);
    });

    test('isActive returns true when device is active', () {
      final activeDevice = tDevice.copyWith(
        currentState: const DeviceState(isActive: true),
      );
      final state = DeviceControlState(device: activeDevice);
      expect(state.isActive, true);
    });

    test('hasPendingCommand returns true when there are pending commands', () {
      final command = DeviceCommand(
        type: DeviceCommandType.powerOn,
        deviceId: 'test',
        parameters: const {},
        timestamp: DateTime.now(),
      );
      final state = DeviceControlState(pendingCommands: [command]);
      expect(state.hasPendingCommand, true);
    });

    test('supports value equality', () {
      final state1 = DeviceControlState(device: tDevice);
      final state2 = DeviceControlState(device: tDevice);
      expect(state1, state2);
    });
  });
}
