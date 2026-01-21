import 'package:demiand_ai/core/error/exceptions.dart';
import 'package:dio/dio.dart';

/// HTTP client wrapper for API calls
class ApiClient {
  /// Creates an ApiClient
  ApiClient(this._dio);

  final Dio _dio;

  /// Performs a GET request
  Future<T> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    T Function(Map<String, dynamic>)? fromJson,
    Options? options,
  }) async {
    try {
      final response = await _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
        options: options,
      );

      return _handleResponse(response, fromJson);
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  /// Performs a POST request
  Future<T> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    T Function(Map<String, dynamic>)? fromJson,
    Options? options,
  }) async {
    try {
      final response = await _dio.post<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );

      return _handleResponse(response, fromJson);
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  /// Performs a PUT request
  Future<T> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    T Function(Map<String, dynamic>)? fromJson,
    Options? options,
  }) async {
    try {
      final response = await _dio.put<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );

      return _handleResponse(response, fromJson);
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  /// Performs a PATCH request
  Future<T> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    T Function(Map<String, dynamic>)? fromJson,
    Options? options,
  }) async {
    try {
      final response = await _dio.patch<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );

      return _handleResponse(response, fromJson);
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  /// Performs a DELETE request
  Future<T> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    T Function(Map<String, dynamic>)? fromJson,
    Options? options,
  }) async {
    try {
      final response = await _dio.delete<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );

      return _handleResponse(response, fromJson);
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  /// Uploads a file
  Future<T> uploadFile<T>(
    String path, {
    required String filePath,
    required String fieldName,
    Map<String, dynamic>? data,
    T Function(Map<String, dynamic>)? fromJson,
    void Function(int, int)? onSendProgress,
  }) async {
    try {
      final formData = FormData.fromMap({
        ...?data,
        fieldName: await MultipartFile.fromFile(filePath),
      });

      final response = await _dio.post<dynamic>(
        path,
        data: formData,
        onSendProgress: onSendProgress,
      );

      return _handleResponse(response, fromJson);
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  T _handleResponse<T>(
    Response<dynamic> response,
    T Function(Map<String, dynamic>)? fromJson,
  ) {
    final data = response.data;

    if (fromJson != null && data is Map<String, dynamic>) {
      return fromJson(data);
    }

    return data as T;
  }

  AppException _mapDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const NetworkException('Connection timeout');
      case DioExceptionType.badResponse:
        return _mapHttpError(e.response!);
      case DioExceptionType.connectionError:
        return const NetworkException('No internet connection');
      case DioExceptionType.cancel:
        return const NetworkException('Request cancelled');
      case DioExceptionType.badCertificate:
        return const NetworkException('Certificate error');
      case DioExceptionType.unknown:
        return UnknownException(e.message ?? 'Unknown error');
    }
  }

  AppException _mapHttpError(Response<dynamic> response) {
    final statusCode = response.statusCode ?? 0;
    final data = response.data;
    final message = data is Map<String, dynamic>
        ? data['message'] as String? ?? 'Unknown error'
        : 'Unknown error';

    switch (statusCode) {
      case 400:
        return ValidationException(message);
      case 401:
        return UnauthorizedException(message);
      case 403:
        return ForbiddenException(message);
      case 404:
        return NotFoundException(message);
      case 422:
        return UnprocessableException(message);
      case 429:
        return RateLimitException(message);
      case >= 500:
        return ServerException.withStatusCode(statusCode, message);
      default:
        return UnknownException(message);
    }
  }
}
