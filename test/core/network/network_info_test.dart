import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:demiand_ai/core/network/network_info.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockConnectivity extends Mock implements Connectivity {}

void main() {
  late NetworkInfoImpl networkInfo;
  late MockConnectivity mockConnectivity;

  setUp(() {
    mockConnectivity = MockConnectivity();
    networkInfo = NetworkInfoImpl(mockConnectivity);
  });

  group('NetworkInfoImpl', () {
    group('isConnected', () {
      test('should return true when connected via WiFi', () async {
        // arrange
        when(() => mockConnectivity.checkConnectivity())
            .thenAnswer((_) async => [ConnectivityResult.wifi]);

        // act
        final result = await networkInfo.isConnected;

        // assert
        expect(result, true);
        verify(() => mockConnectivity.checkConnectivity()).called(1);
      });

      test('should return true when connected via mobile', () async {
        // arrange
        when(() => mockConnectivity.checkConnectivity())
            .thenAnswer((_) async => [ConnectivityResult.mobile]);

        // act
        final result = await networkInfo.isConnected;

        // assert
        expect(result, true);
      });

      test('should return true when connected via ethernet', () async {
        // arrange
        when(() => mockConnectivity.checkConnectivity())
            .thenAnswer((_) async => [ConnectivityResult.ethernet]);

        // act
        final result = await networkInfo.isConnected;

        // assert
        expect(result, true);
      });

      test('should return false when not connected', () async {
        // arrange
        when(() => mockConnectivity.checkConnectivity())
            .thenAnswer((_) async => [ConnectivityResult.none]);

        // act
        final result = await networkInfo.isConnected;

        // assert
        expect(result, false);
      });

      test('should return true when multiple connections exist', () async {
        // arrange
        when(() => mockConnectivity.checkConnectivity()).thenAnswer(
          (_) async => [ConnectivityResult.wifi, ConnectivityResult.mobile],
        );

        // act
        final result = await networkInfo.isConnected;

        // assert
        expect(result, true);
      });
    });
  });
}
