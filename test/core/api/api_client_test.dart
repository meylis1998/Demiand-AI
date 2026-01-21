import 'package:demiand_ai/core/api/api_client.dart';
import 'package:demiand_ai/core/error/exceptions.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockDio extends Mock implements Dio {}

void main() {
  late ApiClient apiClient;
  late MockDio mockDio;

  setUp(() {
    mockDio = MockDio();
    apiClient = ApiClient(mockDio);
  });

  group('ApiClient', () {
    group('get', () {
      test('should return data when response is successful', () async {
        // arrange
        const testPath = '/test';
        final responseData = {'message': 'success'};
        when(() => mockDio.get<dynamic>(
              testPath,
              queryParameters: any(named: 'queryParameters'),
              options: any(named: 'options'),
            )).thenAnswer(
          (_) async => Response(
            data: responseData,
            statusCode: 200,
            requestOptions: RequestOptions(path: testPath),
          ),
        );

        // act
        final result = await apiClient.get<Map<String, dynamic>>(testPath);

        // assert
        expect(result, responseData);
        verify(() => mockDio.get<dynamic>(
              testPath,
              queryParameters: any(named: 'queryParameters'),
              options: any(named: 'options'),
            )).called(1);
      });

      test('should throw NetworkException on connection error', () async {
        // arrange
        const testPath = '/test';
        when(() => mockDio.get<dynamic>(
              testPath,
              queryParameters: any(named: 'queryParameters'),
              options: any(named: 'options'),
            )).thenThrow(
          DioException(
            requestOptions: RequestOptions(path: testPath),
            type: DioExceptionType.connectionError,
          ),
        );

        // act & assert
        expect(
          () => apiClient.get<Map<String, dynamic>>(testPath),
          throwsA(isA<NetworkException>()),
        );
      });

      test('should throw appropriate exception on bad response', () async {
        // arrange
        const testPath = '/test';
        when(() => mockDio.get<dynamic>(
              testPath,
              queryParameters: any(named: 'queryParameters'),
              options: any(named: 'options'),
            )).thenThrow(
          DioException(
            requestOptions: RequestOptions(path: testPath),
            response: Response(
              statusCode: 401,
              data: {'message': 'Unauthorized'},
              requestOptions: RequestOptions(path: testPath),
            ),
            type: DioExceptionType.badResponse,
          ),
        );

        // act & assert
        expect(
          () => apiClient.get<Map<String, dynamic>>(testPath),
          throwsA(isA<UnauthorizedException>()),
        );
      });
    });

    group('post', () {
      test('should return data when POST is successful', () async {
        // arrange
        const testPath = '/test';
        final requestBody = {'name': 'test'};
        final responseData = {'id': '123', 'name': 'test'};
        when(() => mockDio.post<dynamic>(
              testPath,
              data: requestBody,
              queryParameters: any(named: 'queryParameters'),
              options: any(named: 'options'),
            )).thenAnswer(
          (_) async => Response(
            data: responseData,
            statusCode: 201,
            requestOptions: RequestOptions(path: testPath),
          ),
        );

        // act
        final result = await apiClient.post<Map<String, dynamic>>(
          testPath,
          data: requestBody,
        );

        // assert
        expect(result, responseData);
      });

      test('should throw ValidationException on 400 error', () async {
        // arrange
        const testPath = '/test';
        final requestBody = {'name': 'test'};
        when(() => mockDio.post<dynamic>(
              testPath,
              data: requestBody,
              queryParameters: any(named: 'queryParameters'),
              options: any(named: 'options'),
            )).thenThrow(
          DioException(
            requestOptions: RequestOptions(path: testPath),
            response: Response(
              statusCode: 400,
              data: {'message': 'Bad request'},
              requestOptions: RequestOptions(path: testPath),
            ),
            type: DioExceptionType.badResponse,
          ),
        );

        // act & assert
        expect(
          () => apiClient.post<Map<String, dynamic>>(testPath, data: requestBody),
          throwsA(isA<ValidationException>()),
        );
      });

      test('should throw ServerException on 500 error', () async {
        // arrange
        const testPath = '/test';
        final requestBody = {'name': 'test'};
        when(() => mockDio.post<dynamic>(
              testPath,
              data: requestBody,
              queryParameters: any(named: 'queryParameters'),
              options: any(named: 'options'),
            )).thenThrow(
          DioException(
            requestOptions: RequestOptions(path: testPath),
            response: Response(
              statusCode: 500,
              data: {'message': 'Internal server error'},
              requestOptions: RequestOptions(path: testPath),
            ),
            type: DioExceptionType.badResponse,
          ),
        );

        // act & assert
        expect(
          () => apiClient.post<Map<String, dynamic>>(testPath, data: requestBody),
          throwsA(isA<ServerException>()),
        );
      });
    });

    group('put', () {
      test('should return data when PUT is successful', () async {
        // arrange
        const testPath = '/test/123';
        final requestBody = {'name': 'updated'};
        final responseData = {'id': '123', 'name': 'updated'};
        when(() => mockDio.put<dynamic>(
              testPath,
              data: requestBody,
              queryParameters: any(named: 'queryParameters'),
              options: any(named: 'options'),
            )).thenAnswer(
          (_) async => Response(
            data: responseData,
            statusCode: 200,
            requestOptions: RequestOptions(path: testPath),
          ),
        );

        // act
        final result = await apiClient.put<Map<String, dynamic>>(
          testPath,
          data: requestBody,
        );

        // assert
        expect(result, responseData);
      });

      test('should throw NotFoundException on 404 error', () async {
        // arrange
        const testPath = '/test/999';
        final requestBody = {'name': 'updated'};
        when(() => mockDio.put<dynamic>(
              testPath,
              data: requestBody,
              queryParameters: any(named: 'queryParameters'),
              options: any(named: 'options'),
            )).thenThrow(
          DioException(
            requestOptions: RequestOptions(path: testPath),
            response: Response(
              statusCode: 404,
              data: {'message': 'Not found'},
              requestOptions: RequestOptions(path: testPath),
            ),
            type: DioExceptionType.badResponse,
          ),
        );

        // act & assert
        expect(
          () => apiClient.put<Map<String, dynamic>>(testPath, data: requestBody),
          throwsA(isA<NotFoundException>()),
        );
      });
    });

    group('delete', () {
      test('should complete when DELETE is successful', () async {
        // arrange
        const testPath = '/test/123';
        when(() => mockDio.delete<dynamic>(
              testPath,
              data: any(named: 'data'),
              queryParameters: any(named: 'queryParameters'),
              options: any(named: 'options'),
            )).thenAnswer(
          (_) async => Response<dynamic>(
            statusCode: 204,
            requestOptions: RequestOptions(path: testPath),
          ),
        );

        // act & assert
        await expectLater(
          apiClient.delete<void>(testPath),
          completes,
        );
      });

      test('should throw ForbiddenException on 403 error', () async {
        // arrange
        const testPath = '/test/123';
        when(() => mockDio.delete<dynamic>(
              testPath,
              data: any(named: 'data'),
              queryParameters: any(named: 'queryParameters'),
              options: any(named: 'options'),
            )).thenThrow(
          DioException(
            requestOptions: RequestOptions(path: testPath),
            response: Response(
              statusCode: 403,
              data: {'message': 'Forbidden'},
              requestOptions: RequestOptions(path: testPath),
            ),
            type: DioExceptionType.badResponse,
          ),
        );

        // act & assert
        expect(
          () => apiClient.delete<void>(testPath),
          throwsA(isA<ForbiddenException>()),
        );
      });
    });

    group('patch', () {
      test('should return data when PATCH is successful', () async {
        // arrange
        const testPath = '/test/123';
        final requestBody = {'status': 'active'};
        final responseData = {'id': '123', 'status': 'active'};
        when(() => mockDio.patch<dynamic>(
              testPath,
              data: requestBody,
              queryParameters: any(named: 'queryParameters'),
              options: any(named: 'options'),
            )).thenAnswer(
          (_) async => Response(
            data: responseData,
            statusCode: 200,
            requestOptions: RequestOptions(path: testPath),
          ),
        );

        // act
        final result = await apiClient.patch<Map<String, dynamic>>(
          testPath,
          data: requestBody,
        );

        // assert
        expect(result, responseData);
      });
    });

    group('error handling', () {
      test('should throw NetworkException on timeout', () async {
        // arrange
        const testPath = '/test';
        when(() => mockDio.get<dynamic>(
              testPath,
              queryParameters: any(named: 'queryParameters'),
              options: any(named: 'options'),
            )).thenThrow(
          DioException(
            requestOptions: RequestOptions(path: testPath),
            type: DioExceptionType.connectionTimeout,
          ),
        );

        // act & assert
        expect(
          () => apiClient.get<Map<String, dynamic>>(testPath),
          throwsA(isA<NetworkException>()),
        );
      });

      test('should throw RateLimitException on 429 error', () async {
        // arrange
        const testPath = '/test';
        when(() => mockDio.get<dynamic>(
              testPath,
              queryParameters: any(named: 'queryParameters'),
              options: any(named: 'options'),
            )).thenThrow(
          DioException(
            requestOptions: RequestOptions(path: testPath),
            response: Response(
              statusCode: 429,
              data: {'message': 'Too many requests'},
              requestOptions: RequestOptions(path: testPath),
            ),
            type: DioExceptionType.badResponse,
          ),
        );

        // act & assert
        expect(
          () => apiClient.get<Map<String, dynamic>>(testPath),
          throwsA(isA<RateLimitException>()),
        );
      });

      test('should throw UnprocessableException on 422 error', () async {
        // arrange
        const testPath = '/test';
        when(() => mockDio.get<dynamic>(
              testPath,
              queryParameters: any(named: 'queryParameters'),
              options: any(named: 'options'),
            )).thenThrow(
          DioException(
            requestOptions: RequestOptions(path: testPath),
            response: Response(
              statusCode: 422,
              data: {'message': 'Unprocessable entity'},
              requestOptions: RequestOptions(path: testPath),
            ),
            type: DioExceptionType.badResponse,
          ),
        );

        // act & assert
        expect(
          () => apiClient.get<Map<String, dynamic>>(testPath),
          throwsA(isA<UnprocessableException>()),
        );
      });
    });
  });
}
