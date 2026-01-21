import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/devices/domain/entities/device_command.dart';
import 'package:demiand_ai/features/devices/domain/repositories/device_repository.dart';
import 'package:demiand_ai/features/devices/domain/usecases/send_command_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockDeviceRepository extends Mock implements DeviceRepository {}

class FakeDeviceCommand extends Fake implements DeviceCommand {}

void main() {
  late SendCommandUseCase useCase;
  late MockDeviceRepository mockRepository;

  setUpAll(() {
    registerFallbackValue(FakeDeviceCommand());
  });

  setUp(() {
    mockRepository = MockDeviceRepository();
    useCase = SendCommandUseCase(mockRepository);
  });

  group('SendCommandUseCase', () {
    const tDeviceId = 'device-123';
    const tCommand = DeviceCommand(
      deviceId: tDeviceId,
      type: DeviceCommandType.setTemperature,
      parameters: {'temperature': 180},
    );

    final tSuccessResult = DeviceCommandResult.success(
      command: tCommand,
      message: 'Temperature set to 180°C',
    );

    test('should send command and return success result', () async {
      // arrange
      when(() => mockRepository.sendCommand(tCommand))
          .thenAnswer((_) async => Right(tSuccessResult));

      // act
      final result = await useCase(tCommand);

      // assert
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not fail'),
        (commandResult) {
          expect(commandResult.success, true);
          expect(commandResult.message, 'Temperature set to 180°C');
        },
      );
      verify(() => mockRepository.sendCommand(tCommand)).called(1);
    });

    test('should return failure when device is offline', () async {
      // arrange
      const failure = ServerFailure('Device is offline');
      when(() => mockRepository.sendCommand(tCommand))
          .thenAnswer((_) async => const Left(failure));

      // act
      final result = await useCase(tCommand);

      // assert
      expect(result, const Left(failure));
    });

    test('should return failure when command is invalid', () async {
      // arrange
      const invalidCommand = DeviceCommand(
        deviceId: tDeviceId,
        type: DeviceCommandType.setTemperature,
        parameters: {'temperature': -100}, // Invalid temperature
      );
      const failure = ValidationFailure('Invalid temperature value');
      when(() => mockRepository.sendCommand(invalidCommand))
          .thenAnswer((_) async => const Left(failure));

      // act
      final result = await useCase(invalidCommand);

      // assert
      expect(result, const Left(failure));
    });

    test('should return NetworkFailure when no connection', () async {
      // arrange
      const failure = NetworkFailure('No internet connection');
      when(() => mockRepository.sendCommand(tCommand))
          .thenAnswer((_) async => const Left(failure));

      // act
      final result = await useCase(tCommand);

      // assert
      expect(result, const Left(failure));
    });

    test('should handle powerOn command', () async {
      // arrange
      const powerOnCommand = DeviceCommand(
        deviceId: tDeviceId,
        type: DeviceCommandType.powerOn,
      );
      final powerOnResult = DeviceCommandResult.success(
        command: powerOnCommand,
        message: 'Device powered on',
      );
      when(() => mockRepository.sendCommand(powerOnCommand))
          .thenAnswer((_) async => Right(powerOnResult));

      // act
      final result = await useCase(powerOnCommand);

      // assert
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not fail'),
        (commandResult) => expect(commandResult.success, true),
      );
    });

    test('should handle powerOff command', () async {
      // arrange
      const powerOffCommand = DeviceCommand(
        deviceId: tDeviceId,
        type: DeviceCommandType.powerOff,
      );
      final powerOffResult = DeviceCommandResult.success(
        command: powerOffCommand,
        message: 'Device powered off',
      );
      when(() => mockRepository.sendCommand(powerOffCommand))
          .thenAnswer((_) async => Right(powerOffResult));

      // act
      final result = await useCase(powerOffCommand);

      // assert
      expect(result.isRight(), true);
    });

    test('should handle startTimer command with duration', () async {
      // arrange
      const timerCommand = DeviceCommand(
        deviceId: tDeviceId,
        type: DeviceCommandType.startTimer,
        parameters: {'duration': 1800}, // 30 minutes
      );
      final timerResult = DeviceCommandResult.success(
        command: timerCommand,
        message: 'Timer set for 30 minutes',
      );
      when(() => mockRepository.sendCommand(timerCommand))
          .thenAnswer((_) async => Right(timerResult));

      // act
      final result = await useCase(timerCommand);

      // assert
      expect(result.isRight(), true);
    });

    test('should handle preheat command', () async {
      // arrange
      const preheatCommand = DeviceCommand(
        deviceId: tDeviceId,
        type: DeviceCommandType.preheat,
        parameters: {'targetTemperature': 200},
      );
      final preheatResult = DeviceCommandResult.success(
        command: preheatCommand,
        message: 'Preheating to 200°C',
      );
      when(() => mockRepository.sendCommand(preheatCommand))
          .thenAnswer((_) async => Right(preheatResult));

      // act
      final result = await useCase(preheatCommand);

      // assert
      expect(result.isRight(), true);
    });
  });

  group('DeviceCommand', () {
    test('should be equatable', () {
      // arrange
      const command1 = DeviceCommand(
        deviceId: 'device-1',
        type: DeviceCommandType.setTemperature,
        parameters: {'temperature': 180},
      );
      const command2 = DeviceCommand(
        deviceId: 'device-1',
        type: DeviceCommandType.setTemperature,
        parameters: {'temperature': 180},
      );
      const command3 = DeviceCommand(
        deviceId: 'device-1',
        type: DeviceCommandType.setTemperature,
        parameters: {'temperature': 200},
      );

      // assert
      expect(command1, command2);
      expect(command1, isNot(command3));
    });

    test('should convert to JSON correctly', () {
      // arrange
      final timestamp = DateTime(2024, 1, 15, 10, 30);
      final command = DeviceCommand(
        deviceId: 'device-1',
        type: DeviceCommandType.setTemperature,
        parameters: {'temperature': 180},
        timestamp: timestamp,
      );

      // act
      final json = command.toJson();

      // assert
      expect(json['type'], 'setTemperature');
      expect(json['deviceId'], 'device-1');
      expect(json['parameters'], {'temperature': 180});
      expect(json['timestamp'], timestamp.toIso8601String());
    });

    test('should create from JSON correctly', () {
      // arrange
      final json = {
        'type': 'setTemperature',
        'deviceId': 'device-1',
        'parameters': {'temperature': 180},
        'timestamp': '2024-01-15T10:30:00.000',
      };

      // act
      final command = DeviceCommand.fromJson(json);

      // assert
      expect(command.type, DeviceCommandType.setTemperature);
      expect(command.deviceId, 'device-1');
      expect(command.parameters, {'temperature': 180});
      expect(command.timestamp, DateTime(2024, 1, 15, 10, 30));
    });

    test('should handle unknown command type in JSON', () {
      // arrange
      final json = {
        'type': 'unknownCommand',
        'deviceId': 'device-1',
      };

      // act
      final command = DeviceCommand.fromJson(json);

      // assert
      expect(command.type, DeviceCommandType.custom);
    });
  });

  group('DeviceCommandResult', () {
    const tCommand = DeviceCommand(
      deviceId: 'device-1',
      type: DeviceCommandType.powerOn,
    );

    test('should create success result correctly', () {
      // arrange
      final result = DeviceCommandResult.success(
        command: tCommand,
        message: 'OK',
        data: {'status': 'active'},
      );

      // assert
      expect(result.success, true);
      expect(result.message, 'OK');
      expect(result.command, tCommand);
      expect(result.data, {'status': 'active'});
      expect(result.errorCode, isNull);
    });

    test('should create failure result correctly', () {
      // arrange
      final result = DeviceCommandResult.failure(
        command: tCommand,
        message: 'Device not responding',
        errorCode: 'ERR_TIMEOUT',
      );

      // assert
      expect(result.success, false);
      expect(result.message, 'Device not responding');
      expect(result.command, tCommand);
      expect(result.errorCode, 'ERR_TIMEOUT');
    });

    test('should be equatable', () {
      // arrange
      final result1 = DeviceCommandResult.success(
        command: tCommand,
        message: 'OK',
      );
      final result2 = DeviceCommandResult.success(
        command: tCommand,
        message: 'OK',
      );
      final result3 = DeviceCommandResult.failure(
        command: tCommand,
        message: 'Failed',
      );

      // assert
      expect(result1, result2);
      expect(result1, isNot(result3));
    });
  });

  group('DeviceCommandType', () {
    test('should have correct display names', () {
      expect(DeviceCommandType.powerOn.displayName, 'Power On');
      expect(DeviceCommandType.powerOff.displayName, 'Power Off');
      expect(DeviceCommandType.setTemperature.displayName, 'Set Temperature');
      expect(DeviceCommandType.setMode.displayName, 'Set Mode');
      expect(DeviceCommandType.startTimer.displayName, 'Start Timer');
      expect(DeviceCommandType.stopTimer.displayName, 'Stop Timer');
      expect(DeviceCommandType.pause.displayName, 'Pause');
      expect(DeviceCommandType.resume.displayName, 'Resume');
      expect(DeviceCommandType.startPreset.displayName, 'Start Preset');
      expect(DeviceCommandType.cancel.displayName, 'Cancel');
      expect(DeviceCommandType.preheat.displayName, 'Preheat');
      expect(DeviceCommandType.startCooking.displayName, 'Start Cooking');
      expect(DeviceCommandType.setFanSpeed.displayName, 'Set Fan Speed');
      expect(DeviceCommandType.toggleLight.displayName, 'Toggle Light');
      expect(DeviceCommandType.setParameters.displayName, 'Set Parameters');
      expect(DeviceCommandType.tare.displayName, 'Tare');
      expect(DeviceCommandType.custom.displayName, 'Custom');
    });
  });
}
