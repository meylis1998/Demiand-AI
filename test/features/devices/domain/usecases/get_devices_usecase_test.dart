import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/devices/domain/entities/device.dart';
import 'package:demiand_ai/features/devices/domain/repositories/device_repository.dart';
import 'package:demiand_ai/features/devices/domain/usecases/get_devices_usecase.dart';
import 'package:demiand_ai/shared/domain/usecases/usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockDeviceRepository extends Mock implements DeviceRepository {}

void main() {
  late GetDevicesUseCase useCase;
  late MockDeviceRepository mockRepository;

  setUp(() {
    mockRepository = MockDeviceRepository();
    useCase = GetDevicesUseCase(mockRepository);
  });

  final tDevices = [
    Device(
      id: 'device-1',
      name: 'Smart Oven',
      type: DeviceType.oven,
      status: DeviceStatus.online,
      model: 'OV-2000',
      manufacturer: 'SmartCook',
      capabilities: [
        DeviceCapability.temperatureControl,
        DeviceCapability.timer,
      ],
    ),
    Device(
      id: 'device-2',
      name: 'Coffee Maker',
      type: DeviceType.coffeeMaker,
      status: DeviceStatus.offline,
      model: 'CM-500',
      manufacturer: 'BrewMaster',
    ),
  ];

  group('GetDevicesUseCase', () {
    test('should return list of devices when successful', () async {
      // arrange
      when(() => mockRepository.getDevices())
          .thenAnswer((_) async => Right(tDevices));

      // act
      final result = await useCase(const NoParams());

      // assert
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not fail'),
        (devices) {
          expect(devices.length, 2);
          expect(devices[0].name, 'Smart Oven');
          expect(devices[1].name, 'Coffee Maker');
        },
      );
      verify(() => mockRepository.getDevices()).called(1);
      verifyNoMoreInteractions(mockRepository);
    });

    test('should return empty list when no devices registered', () async {
      // arrange
      when(() => mockRepository.getDevices())
          .thenAnswer((_) async => const Right([]));

      // act
      final result = await useCase(const NoParams());

      // assert
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not fail'),
        (devices) => expect(devices, isEmpty),
      );
    });

    test('should return ServerFailure when server error occurs', () async {
      // arrange
      const failure = ServerFailure('Server error');
      when(() => mockRepository.getDevices())
          .thenAnswer((_) async => const Left(failure));

      // act
      final result = await useCase(const NoParams());

      // assert
      expect(result, const Left(failure));
    });

    test('should return NetworkFailure when no internet', () async {
      // arrange
      const failure = NetworkFailure('No internet connection');
      when(() => mockRepository.getDevices())
          .thenAnswer((_) async => const Left(failure));

      // act
      final result = await useCase(const NoParams());

      // assert
      expect(result, const Left(failure));
    });

    test('should return CacheFailure when cache error occurs', () async {
      // arrange
      const failure = CacheFailure('Failed to load cached devices');
      when(() => mockRepository.getDevices())
          .thenAnswer((_) async => const Left(failure));

      // act
      final result = await useCase(const NoParams());

      // assert
      expect(result, const Left(failure));
    });
  });

  group('Device', () {
    test('should correctly identify online device', () {
      // arrange
      const device = Device(
        id: '1',
        name: 'Test',
        type: DeviceType.oven,
        status: DeviceStatus.online,
      );

      // assert
      expect(device.isOnline, true);
    });

    test('should correctly identify offline device', () {
      // arrange
      const device = Device(
        id: '1',
        name: 'Test',
        type: DeviceType.oven,
        status: DeviceStatus.offline,
      );

      // assert
      expect(device.isOnline, false);
    });

    test('should correctly check temperature capability', () {
      // arrange
      const deviceWithTemp = Device(
        id: '1',
        name: 'Test',
        type: DeviceType.oven,
        status: DeviceStatus.online,
        capabilities: [DeviceCapability.temperatureControl],
      );
      const deviceWithoutTemp = Device(
        id: '2',
        name: 'Test',
        type: DeviceType.scale,
        status: DeviceStatus.online,
        capabilities: [DeviceCapability.weight],
      );

      // assert
      expect(deviceWithTemp.supportsTemperature, true);
      expect(deviceWithoutTemp.supportsTemperature, false);
    });

    test('should correctly check timer capability', () {
      // arrange
      const deviceWithTimer = Device(
        id: '1',
        name: 'Test',
        type: DeviceType.oven,
        status: DeviceStatus.online,
        capabilities: [DeviceCapability.timer],
      );
      const deviceWithoutTimer = Device(
        id: '2',
        name: 'Test',
        type: DeviceType.scale,
        status: DeviceStatus.online,
      );

      // assert
      expect(deviceWithTimer.supportsTimer, true);
      expect(deviceWithoutTimer.supportsTimer, false);
    });
  });
}
