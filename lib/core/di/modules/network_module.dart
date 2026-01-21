import 'package:demiand_ai/core/config/app_config.dart';
import 'package:demiand_ai/core/di/injection.dart';
import 'package:dio/dio.dart';

/// Creates and configures the Dio HTTP client
Dio createDio() {
  final config = getIt<AppConfig>();

  final dio = Dio(
    BaseOptions(
      baseUrl: config.apiBaseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  if (config.enableLogging) {
    dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        logPrint: print,
      ),
    );
  }

  return dio;
}
