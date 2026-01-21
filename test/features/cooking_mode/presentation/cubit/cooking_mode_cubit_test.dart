import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/cooking_mode/domain/entities/cooking_session.dart';
import 'package:demiand_ai/features/cooking_mode/domain/usecases/cooking_session_usecases.dart';
import 'package:demiand_ai/features/cooking_mode/presentation/cubit/cooking_mode_cubit.dart';
import 'package:demiand_ai/features/cooking_mode/presentation/cubit/cooking_mode_state.dart';
import 'package:demiand_ai/features/devices/domain/entities/device.dart';
import 'package:demiand_ai/features/recipes/domain/entities/ingredient.dart';
import 'package:demiand_ai/features/recipes/domain/entities/recipe.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockStartCookingSessionUseCase extends Mock
    implements StartCookingSessionUseCase {}

class MockGetCookingSessionUseCase extends Mock
    implements GetCookingSessionUseCase {}

class MockNavigateStepUseCase extends Mock implements NavigateStepUseCase {}

class MockControlSessionUseCase extends Mock implements ControlSessionUseCase {}

class MockManageDeviceConnectionUseCase extends Mock
    implements ManageDeviceConnectionUseCase {}

class MockSendDeviceCommandUseCase extends Mock
    implements SendDeviceCommandUseCase {}

class MockManageTimerUseCase extends Mock implements ManageTimerUseCase {}

class MockSubscribeToCookingUpdatesUseCase extends Mock
    implements SubscribeToCookingUpdatesUseCase {}

void main() {
  late MockStartCookingSessionUseCase mockStartSession;
  late MockGetCookingSessionUseCase mockGetSession;
  late MockNavigateStepUseCase mockNavigateStep;
  late MockControlSessionUseCase mockControlSession;
  late MockManageDeviceConnectionUseCase mockManageDevice;
  late MockSendDeviceCommandUseCase mockSendCommand;
  late MockManageTimerUseCase mockManageTimer;
  late MockSubscribeToCookingUpdatesUseCase mockSubscribe;

  late StreamController<CookingSession> sessionStreamController;
  late StreamController<List<CookingTimer>> timerStreamController;

  setUp(() {
    mockStartSession = MockStartCookingSessionUseCase();
    mockGetSession = MockGetCookingSessionUseCase();
    mockNavigateStep = MockNavigateStepUseCase();
    mockControlSession = MockControlSessionUseCase();
    mockManageDevice = MockManageDeviceConnectionUseCase();
    mockSendCommand = MockSendDeviceCommandUseCase();
    mockManageTimer = MockManageTimerUseCase();
    mockSubscribe = MockSubscribeToCookingUpdatesUseCase();

    sessionStreamController = StreamController<CookingSession>.broadcast();
    timerStreamController = StreamController<List<CookingTimer>>.broadcast();
  });

  tearDown(() {
    sessionStreamController.close();
    timerStreamController.close();
  });

  final tIngredients = [
    const Ingredient(
      id: 'ing-1',
      name: 'Flour',
      amount: 2.0,
      unit: IngredientUnit.cup,
    ),
    const Ingredient(
      id: 'ing-2',
      name: 'Sugar',
      amount: 1.0,
      unit: IngredientUnit.cup,
    ),
  ];

  final tSteps = [
    const RecipeStep(
      stepNumber: 1,
      instruction: 'Preheat oven to 350°F',
      duration: 5,
    ),
    const RecipeStep(
      stepNumber: 2,
      instruction: 'Mix ingredients',
      duration: 10,
    ),
    const RecipeStep(
      stepNumber: 3,
      instruction: 'Bake for 30 minutes',
      duration: 30,
    ),
  ];

  final tRecipe = Recipe(
    id: 'recipe-1',
    title: 'Chocolate Cake',
    description: 'Delicious chocolate cake',
    ingredients: tIngredients,
    steps: tSteps,
    prepTime: 15,
    cookTime: 30,
    servings: 8,
    difficulty: RecipeDifficulty.medium,
    cuisine: 'American',
    authorName: 'Chef John',
  );

  const tDevice = Device(
    id: 'device-1',
    name: 'Smart Oven',
    type: DeviceType.oven,
    status: DeviceStatus.online,
    firmwareVersion: '1.0.0',
  );

  final tSession = CookingSession(
    id: 'session-1',
    recipe: tRecipe,
    currentStepIndex: 0,
    status: CookingSessionStatus.inProgress,
    startedAt: DateTime(2024, 1, 1, 10, 0),
    servings: 8,
    connectedDevices: const [],
    activeTimers: const [],
  );

  final tTimer = const CookingTimer(
    id: 'timer-1',
    label: 'Baking',
    totalSeconds: 1800,
    remainingSeconds: 1800,
    stepIndex: 2,
  );

  setUpAll(() {
    registerFallbackValue(tRecipe);
    registerFallbackValue(tDevice);
  });

  CookingModeCubit buildCubit() {
    return CookingModeCubit(
      startSession: mockStartSession,
      getSession: mockGetSession,
      navigateStep: mockNavigateStep,
      controlSession: mockControlSession,
      manageDevice: mockManageDevice,
      sendCommand: mockSendCommand,
      manageTimer: mockManageTimer,
      subscribe: mockSubscribe,
    );
  }

  group('CookingModeCubit', () {
    test('initial state is CookingModeInitial', () {
      expect(buildCubit().state, const CookingModeInitial());
    });

    group('startCooking', () {
      blocTest<CookingModeCubit, CookingModeState>(
        'emits [loading, active] when startCooking succeeds',
        build: () {
          when(() => mockManageDevice.getCompatible(any()))
              .thenAnswer((_) async => const Right([tDevice]));
          when(() => mockStartSession(
                recipe: any(named: 'recipe'),
                servings: any(named: 'servings'),
                devices: any(named: 'devices'),
              )).thenAnswer((_) async => Right(tSession));
          when(() => mockSubscribe.session(any()))
              .thenAnswer((_) => sessionStreamController.stream);
          when(() => mockSubscribe.timers(any()))
              .thenAnswer((_) => timerStreamController.stream);
          return buildCubit();
        },
        act: (cubit) => cubit.startCooking(recipe: tRecipe, servings: 8),
        expect: () => [
          const CookingModeLoading(),
          isA<CookingModeActive>()
              .having((s) => s.session, 'session', tSession)
              .having((s) => s.availableDevices.length, 'availableDevices', 1),
        ],
        verify: (_) {
          verify(() => mockStartSession(
                recipe: tRecipe,
                servings: 8,
                devices: null,
              )).called(1);
        },
      );

      blocTest<CookingModeCubit, CookingModeState>(
        'emits [loading, error] when startCooking fails',
        build: () {
          when(() => mockManageDevice.getCompatible(any()))
              .thenAnswer((_) async => const Right([]));
          when(() => mockStartSession(
                recipe: any(named: 'recipe'),
                servings: any(named: 'servings'),
                devices: any(named: 'devices'),
              )).thenAnswer((_) async => const Left(ServerFailure('Start failed')));
          return buildCubit();
        },
        act: (cubit) => cubit.startCooking(recipe: tRecipe),
        expect: () => [
          const CookingModeLoading(),
          const CookingModeError(message: 'Start failed'),
        ],
      );
    });

    group('loadSession', () {
      blocTest<CookingModeCubit, CookingModeState>(
        'emits [loading, active] when loadSession succeeds',
        build: () {
          when(() => mockGetSession(any()))
              .thenAnswer((_) async => Right(tSession));
          when(() => mockSubscribe.session(any()))
              .thenAnswer((_) => sessionStreamController.stream);
          when(() => mockSubscribe.timers(any()))
              .thenAnswer((_) => timerStreamController.stream);
          return buildCubit();
        },
        act: (cubit) => cubit.loadSession('session-1'),
        expect: () => [
          const CookingModeLoading(),
          isA<CookingModeActive>()
              .having((s) => s.session, 'session', tSession),
        ],
        verify: (_) {
          verify(() => mockGetSession('session-1')).called(1);
        },
      );

      blocTest<CookingModeCubit, CookingModeState>(
        'emits [loading, error] when loadSession fails',
        build: () {
          when(() => mockGetSession(any())).thenAnswer(
              (_) async => const Left(ServerFailure('Session not found')));
          return buildCubit();
        },
        act: (cubit) => cubit.loadSession('session-1'),
        expect: () => [
          const CookingModeLoading(),
          const CookingModeError(message: 'Session not found'),
        ],
      );
    });

    group('nextStep', () {
      blocTest<CookingModeCubit, CookingModeState>(
        'does nothing when not in active state',
        build: () => buildCubit(),
        act: (cubit) => cubit.nextStep(),
        expect: () => [],
      );

      blocTest<CookingModeCubit, CookingModeState>(
        'navigates to next step successfully',
        build: () {
          final nextSession = tSession.copyWith(currentStepIndex: 1);
          when(() => mockNavigateStep.next(any()))
              .thenAnswer((_) async => Right(nextSession));
          return buildCubit();
        },
        seed: () => CookingModeActive(session: tSession),
        act: (cubit) => cubit.nextStep(),
        expect: () => [],
        verify: (_) {
          verify(() => mockNavigateStep.next('session-1')).called(1);
        },
      );

      blocTest<CookingModeCubit, CookingModeState>(
        'emits completed state when session completes',
        build: () {
          final completedSession = tSession.copyWith(
            status: CookingSessionStatus.completed,
            currentStepIndex: 2,
          );
          when(() => mockNavigateStep.next(any()))
              .thenAnswer((_) async => Right(completedSession));
          return buildCubit();
        },
        seed: () => CookingModeActive(session: tSession.copyWith(currentStepIndex: 2)),
        act: (cubit) => cubit.nextStep(),
        expect: () => [
          isA<CookingModeCompleted>(),
        ],
      );

      blocTest<CookingModeCubit, CookingModeState>(
        'emits error message when nextStep fails',
        build: () {
          when(() => mockNavigateStep.next(any()))
              .thenAnswer((_) async => const Left(ServerFailure('Navigation failed')));
          return buildCubit();
        },
        seed: () => CookingModeActive(session: tSession),
        act: (cubit) => cubit.nextStep(),
        expect: () => [
          isA<CookingModeActive>()
              .having((s) => s.message, 'message', 'Navigation failed'),
        ],
      );
    });

    group('previousStep', () {
      blocTest<CookingModeCubit, CookingModeState>(
        'navigates to previous step successfully',
        build: () {
          final prevSession = tSession.copyWith(currentStepIndex: 0);
          when(() => mockNavigateStep.previous(any()))
              .thenAnswer((_) async => Right(prevSession));
          return buildCubit();
        },
        seed: () => CookingModeActive(session: tSession.copyWith(currentStepIndex: 1)),
        act: (cubit) => cubit.previousStep(),
        expect: () => [],
        verify: (_) {
          verify(() => mockNavigateStep.previous('session-1')).called(1);
        },
      );
    });

    group('goToStep', () {
      blocTest<CookingModeCubit, CookingModeState>(
        'navigates to specific step successfully',
        build: () {
          final targetSession = tSession.copyWith(currentStepIndex: 2);
          when(() => mockNavigateStep.goTo(any(), any()))
              .thenAnswer((_) async => Right(targetSession));
          return buildCubit();
        },
        seed: () => CookingModeActive(session: tSession),
        act: (cubit) => cubit.goToStep(2),
        expect: () => [],
        verify: (_) {
          verify(() => mockNavigateStep.goTo('session-1', 2)).called(1);
        },
      );
    });

    group('pauseSession', () {
      blocTest<CookingModeCubit, CookingModeState>(
        'pauses session successfully',
        build: () {
          final pausedSession =
              tSession.copyWith(status: CookingSessionStatus.paused);
          when(() => mockControlSession.pause(any()))
              .thenAnswer((_) async => Right(pausedSession));
          return buildCubit();
        },
        seed: () => CookingModeActive(session: tSession),
        act: (cubit) => cubit.pauseSession(),
        expect: () => [],
        verify: (_) {
          verify(() => mockControlSession.pause('session-1')).called(1);
        },
      );

      blocTest<CookingModeCubit, CookingModeState>(
        'emits error message when pause fails',
        build: () {
          when(() => mockControlSession.pause(any()))
              .thenAnswer((_) async => const Left(ServerFailure('Pause failed')));
          return buildCubit();
        },
        seed: () => CookingModeActive(session: tSession),
        act: (cubit) => cubit.pauseSession(),
        expect: () => [
          isA<CookingModeActive>()
              .having((s) => s.message, 'message', 'Pause failed'),
        ],
      );
    });

    group('resumeSession', () {
      blocTest<CookingModeCubit, CookingModeState>(
        'resumes session successfully',
        build: () {
          final resumedSession =
              tSession.copyWith(status: CookingSessionStatus.inProgress);
          when(() => mockControlSession.resume(any()))
              .thenAnswer((_) async => Right(resumedSession));
          return buildCubit();
        },
        seed: () => CookingModeActive(
          session: tSession.copyWith(status: CookingSessionStatus.paused),
        ),
        act: (cubit) => cubit.resumeSession(),
        expect: () => [],
        verify: (_) {
          verify(() => mockControlSession.resume('session-1')).called(1);
        },
      );
    });

    group('completeSession', () {
      blocTest<CookingModeCubit, CookingModeState>(
        'completes session successfully',
        build: () {
          final completedSession =
              tSession.copyWith(status: CookingSessionStatus.completed);
          when(() => mockControlSession.complete(any()))
              .thenAnswer((_) async => Right(completedSession));
          return buildCubit();
        },
        seed: () => CookingModeActive(session: tSession),
        act: (cubit) => cubit.completeSession(),
        expect: () => [
          isA<CookingModeCompleted>()
              .having((s) => s.session.status, 'status', CookingSessionStatus.completed),
        ],
        verify: (_) {
          verify(() => mockControlSession.complete('session-1')).called(1);
        },
      );
    });

    group('cancelSession', () {
      blocTest<CookingModeCubit, CookingModeState>(
        'cancels session and returns to initial state',
        build: () {
          when(() => mockControlSession.cancel(any()))
              .thenAnswer((_) async => const Right(null));
          return buildCubit();
        },
        seed: () => CookingModeActive(session: tSession),
        act: (cubit) => cubit.cancelSession(),
        expect: () => [
          const CookingModeInitial(),
        ],
        verify: (_) {
          verify(() => mockControlSession.cancel('session-1')).called(1);
        },
      );
    });

    group('connectDevice', () {
      blocTest<CookingModeCubit, CookingModeState>(
        'connects device successfully',
        build: () {
          when(() => mockManageDevice.connect(
                sessionId: any(named: 'sessionId'),
                device: any(named: 'device'),
              )).thenAnswer((_) async => Right(tSession));
          return buildCubit();
        },
        seed: () => CookingModeActive(session: tSession),
        act: (cubit) => cubit.connectDevice(tDevice),
        expect: () => [],
        verify: (_) {
          verify(() => mockManageDevice.connect(
                sessionId: 'session-1',
                device: tDevice,
              )).called(1);
        },
      );
    });

    group('disconnectDevice', () {
      blocTest<CookingModeCubit, CookingModeState>(
        'disconnects device successfully',
        build: () {
          when(() => mockManageDevice.disconnect(
                sessionId: any(named: 'sessionId'),
                deviceId: any(named: 'deviceId'),
              )).thenAnswer((_) async => Right(tSession));
          return buildCubit();
        },
        seed: () => CookingModeActive(session: tSession),
        act: (cubit) => cubit.disconnectDevice('device-1'),
        expect: () => [],
        verify: (_) {
          verify(() => mockManageDevice.disconnect(
                sessionId: 'session-1',
                deviceId: 'device-1',
              )).called(1);
        },
      );
    });

    group('executeStepAction', () {
      blocTest<CookingModeCubit, CookingModeState>(
        'executes step action successfully',
        build: () {
          when(() => mockSendCommand.executeStepAction(any()))
              .thenAnswer((_) async => const Right(null));
          return buildCubit();
        },
        seed: () => CookingModeActive(session: tSession),
        act: (cubit) => cubit.executeStepAction(),
        expect: () => [
          isA<CookingModeActive>()
              .having((s) => s.isExecutingAction, 'isExecutingAction', true),
          isA<CookingModeActive>()
              .having((s) => s.isExecutingAction, 'isExecutingAction', false)
              .having((s) => s.message, 'message', 'Device action executed'),
        ],
      );

      blocTest<CookingModeCubit, CookingModeState>(
        'emits error when step action fails',
        build: () {
          when(() => mockSendCommand.executeStepAction(any()))
              .thenAnswer((_) async => const Left(ServerFailure('Action failed')));
          return buildCubit();
        },
        seed: () => CookingModeActive(session: tSession),
        act: (cubit) => cubit.executeStepAction(),
        expect: () => [
          isA<CookingModeActive>()
              .having((s) => s.isExecutingAction, 'isExecutingAction', true),
          isA<CookingModeActive>()
              .having((s) => s.isExecutingAction, 'isExecutingAction', false)
              .having((s) => s.message, 'message', 'Action failed'),
        ],
      );
    });

    group('startTimer', () {
      blocTest<CookingModeCubit, CookingModeState>(
        'starts timer successfully',
        build: () {
          when(() => mockManageTimer.start(
                sessionId: any(named: 'sessionId'),
                label: any(named: 'label'),
                durationSeconds: any(named: 'durationSeconds'),
              )).thenAnswer((_) async => Right(tTimer));
          return buildCubit();
        },
        seed: () => CookingModeActive(session: tSession),
        act: (cubit) => cubit.startTimer(
          label: 'Baking',
          durationSeconds: 1800,
        ),
        expect: () => [],
        verify: (_) {
          verify(() => mockManageTimer.start(
                sessionId: 'session-1',
                label: 'Baking',
                durationSeconds: 1800,
              )).called(1);
        },
      );
    });

    group('pauseTimer', () {
      blocTest<CookingModeCubit, CookingModeState>(
        'pauses timer successfully',
        build: () {
          when(() => mockManageTimer.pause(
                sessionId: any(named: 'sessionId'),
                timerId: any(named: 'timerId'),
              )).thenAnswer((_) async => Right(tTimer.copyWith(isRunning: false)));
          return buildCubit();
        },
        seed: () => CookingModeActive(session: tSession),
        act: (cubit) => cubit.pauseTimer('timer-1'),
        expect: () => [],
        verify: (_) {
          verify(() => mockManageTimer.pause(
                sessionId: 'session-1',
                timerId: 'timer-1',
              )).called(1);
        },
      );
    });

    group('resumeTimer', () {
      blocTest<CookingModeCubit, CookingModeState>(
        'resumes timer successfully',
        build: () {
          when(() => mockManageTimer.resume(
                sessionId: any(named: 'sessionId'),
                timerId: any(named: 'timerId'),
              )).thenAnswer((_) async => Right(tTimer));
          return buildCubit();
        },
        seed: () => CookingModeActive(session: tSession),
        act: (cubit) => cubit.resumeTimer('timer-1'),
        expect: () => [],
        verify: (_) {
          verify(() => mockManageTimer.resume(
                sessionId: 'session-1',
                timerId: 'timer-1',
              )).called(1);
        },
      );
    });

    group('cancelTimer', () {
      blocTest<CookingModeCubit, CookingModeState>(
        'cancels timer successfully',
        build: () {
          when(() => mockManageTimer.cancel(
                sessionId: any(named: 'sessionId'),
                timerId: any(named: 'timerId'),
              )).thenAnswer((_) async => const Right(null));
          return buildCubit();
        },
        seed: () => CookingModeActive(session: tSession),
        act: (cubit) => cubit.cancelTimer('timer-1'),
        expect: () => [],
        verify: (_) {
          verify(() => mockManageTimer.cancel(
                sessionId: 'session-1',
                timerId: 'timer-1',
              )).called(1);
        },
      );
    });
  });

  group('CookingModeState', () {
    test('CookingModeInitial has correct props', () {
      const state = CookingModeInitial();
      expect(state.props, isEmpty);
    });

    test('CookingModeLoading has correct props', () {
      const state = CookingModeLoading();
      expect(state.props, isEmpty);
    });

    test('CookingModeActive has correct props', () {
      final state = CookingModeActive(
        session: tSession,
        availableDevices: const [tDevice],
        isExecutingAction: true,
        message: 'Test message',
      );
      expect(state.props, [tSession, const [tDevice], true, 'Test message']);
    });

    test('CookingModeActive copyWith works correctly', () {
      final state = CookingModeActive(session: tSession);
      final newState = state.copyWith(message: 'New message');
      expect(newState.message, 'New message');
      expect(newState.session, tSession);
    });

    test('CookingModeCompleted has correct props', () {
      final state = CookingModeCompleted(session: tSession);
      expect(state.props, [tSession]);
    });

    test('CookingModeError has correct props', () {
      final state = CookingModeError(message: 'Error', session: tSession);
      expect(state.props, ['Error', tSession]);
    });
  });
}
