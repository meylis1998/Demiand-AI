import 'package:demiand_ai/core/api/api_endpoints.dart';
import 'package:demiand_ai/core/events/event_bus.dart';
import 'package:demiand_ai/core/services/secure_storage.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Interceptor for adding authentication headers
class AuthInterceptor extends Interceptor {
  /// Creates an AuthInterceptor
  AuthInterceptor(this._storage);

  final SecureStorage _storage;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _storage.getAccessToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }
}

/// Interceptor for handling token refresh
class TokenRefreshInterceptor extends Interceptor {
  /// Creates a TokenRefreshInterceptor
  TokenRefreshInterceptor({
    required SecureStorage storage,
    required Dio dio,
    required EventBus eventBus,
  })  : _storage = storage,
        _dio = dio,
        _eventBus = eventBus;

  final SecureStorage _storage;
  final Dio _dio;
  final EventBus _eventBus;
  bool _isRefreshing = false;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401 && !_isRefreshing) {
      _isRefreshing = true;

      try {
        final refreshed = await _refreshToken();
        if (refreshed) {
          // Retry original request
          final response = await _retry(err.requestOptions);
          _isRefreshing = false;
          return handler.resolve(response);
        }
      } catch (e) {
        if (kDebugMode) {
          debugPrint('Token refresh failed: $e');
        }
      }

      _isRefreshing = false;
      // Clear tokens and emit session expired event
      await _storage.clearAuth();
      _eventBus.fire(const SessionExpired());
    }

    handler.next(err);
  }

  Future<bool> _refreshToken() async {
    final refreshToken = await _storage.getRefreshToken();
    if (refreshToken == null) return false;

    try {
      final response = await Dio().post<Map<String, dynamic>>(
        '${_dio.options.baseUrl}${ApiEndpoints.refreshToken}',
        data: {'refresh_token': refreshToken},
      );

      final data = response.data;
      if (data != null) {
        final accessToken = data['access_token'] as String?;
        final newRefreshToken = data['refresh_token'] as String?;
        final expiresAt = data['expires_at'] != null
            ? DateTime.tryParse(data['expires_at'] as String)
            : null;

        if (accessToken != null && newRefreshToken != null) {
          await _storage.saveTokens(
            accessToken: accessToken,
            refreshToken: newRefreshToken,
            expiresAt: expiresAt,
          );
          return true;
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Token refresh error: $e');
      }
    }

    return false;
  }

  Future<Response<dynamic>> _retry(RequestOptions requestOptions) async {
    final token = await _storage.getAccessToken();
    final options = Options(
      method: requestOptions.method,
      headers: {
        ...requestOptions.headers,
        'Authorization': 'Bearer $token',
      },
    );

    return _dio.request<dynamic>(
      requestOptions.path,
      data: requestOptions.data,
      queryParameters: requestOptions.queryParameters,
      options: options,
    );
  }
}

/// Interceptor for retrying failed requests
class RetryInterceptor extends Interceptor {
  /// Creates a RetryInterceptor
  RetryInterceptor(this._dio, {this.retries = 3});

  final Dio _dio;
  final int retries;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final extra = err.requestOptions.extra;
    final retryCount = extra['retryCount'] as int? ?? 0;

    // Only retry on connection errors, not on HTTP errors
    if (_shouldRetry(err) && retryCount < retries) {
      await Future<void>.delayed(
        Duration(milliseconds: 100 * (retryCount + 1)),
      );

      try {
        err.requestOptions.extra['retryCount'] = retryCount + 1;
        final response = await _dio.fetch<dynamic>(err.requestOptions);
        return handler.resolve(response);
      } catch (e) {
        // Continue to next handler if retry fails
      }
    }

    handler.next(err);
  }

  bool _shouldRetry(DioException err) {
    return err.type == DioExceptionType.connectionError ||
        err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.receiveTimeout;
  }
}

/// Interceptor for logging requests and responses
class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint('┌───────────────────────────────────────────────────────');
      debugPrint('│ REQUEST: ${options.method} ${options.uri}');
      debugPrint('│ Headers: ${options.headers}');
      if (options.data != null) {
        debugPrint('│ Body: ${options.data}');
      }
      debugPrint('└───────────────────────────────────────────────────────');
    }
    handler.next(options);
  }

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint('┌───────────────────────────────────────────────────────');
      debugPrint('│ RESPONSE: ${response.statusCode} ${response.requestOptions.uri}');
      debugPrint('│ Data: ${response.data}');
      debugPrint('└───────────────────────────────────────────────────────');
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint('┌───────────────────────────────────────────────────────');
      debugPrint('│ ERROR: ${err.type} ${err.requestOptions.uri}');
      debugPrint('│ Message: ${err.message}');
      if (err.response != null) {
        debugPrint('│ Response: ${err.response?.data}');
      }
      debugPrint('└───────────────────────────────────────────────────────');
    }
    handler.next(err);
  }
}
