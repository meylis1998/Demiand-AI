import 'package:demiand_ai/core/config/environment.dart';

/// Application configuration for different environments
enum AppConfig {
  /// Development configuration
  dev._(
    environment: Environment.dev,
    apiBaseUrl: 'https://api-dev.smartchef.com/v1',
    wsBaseUrl: 'wss://ws-dev.smartchef.com',
    cdnBaseUrl: 'https://cdn-dev.smartchef.com',
    enableAnalytics: false,
    enableCrashReporting: false,
    enableLogging: true,
  ),

  /// Staging configuration
  staging._(
    environment: Environment.staging,
    apiBaseUrl: 'https://api-staging.smartchef.com/v1',
    wsBaseUrl: 'wss://ws-staging.smartchef.com',
    cdnBaseUrl: 'https://cdn-staging.smartchef.com',
    enableAnalytics: true,
    enableCrashReporting: true,
    enableLogging: true,
  ),

  /// Production configuration
  prod._(
    environment: Environment.prod,
    apiBaseUrl: 'https://api.smartchef.com/v1',
    wsBaseUrl: 'wss://ws.smartchef.com',
    cdnBaseUrl: 'https://cdn.smartchef.com',
    enableAnalytics: true,
    enableCrashReporting: true,
    enableLogging: false,
  ),

  /// Test configuration
  test._(
    environment: Environment.test,
    apiBaseUrl: 'http://localhost:8080/v1',
    wsBaseUrl: 'ws://localhost:8080',
    cdnBaseUrl: 'http://localhost:8080/cdn',
    enableAnalytics: false,
    enableCrashReporting: false,
    enableLogging: false,
  );

  /// Creates an AppConfig instance
  const AppConfig._({
    required this.environment,
    required this.apiBaseUrl,
    required this.wsBaseUrl,
    required this.cdnBaseUrl,
    required this.enableAnalytics,
    required this.enableCrashReporting,
    required this.enableLogging,
  });

  /// Current environment
  final Environment environment;

  /// Base URL for API calls
  final String apiBaseUrl;

  /// Base URL for WebSocket connections
  final String wsBaseUrl;

  /// Base URL for CDN assets
  final String cdnBaseUrl;

  /// Whether analytics is enabled
  final bool enableAnalytics;

  /// Whether crash reporting is enabled
  final bool enableCrashReporting;

  /// Whether logging is enabled
  final bool enableLogging;

  /// Gets the config for the given environment
  static AppConfig fromEnvironment(Environment env) {
    switch (env) {
      case Environment.dev:
        return dev;
      case Environment.staging:
        return staging;
      case Environment.prod:
        return prod;
      case Environment.test:
        return test;
    }
  }
}
