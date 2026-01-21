/// Environment types for the application
enum Environment {
  /// Development environment
  dev,

  /// Staging environment
  staging,

  /// Production environment
  prod,

  /// Test environment
  test,
}

/// Extension on Environment to provide additional utilities
extension EnvironmentX on Environment {
  /// Returns true if this is a development environment
  bool get isDev => this == Environment.dev;

  /// Returns true if this is a staging environment
  bool get isStaging => this == Environment.staging;

  /// Returns true if this is a production environment
  bool get isProd => this == Environment.prod;

  /// Returns true if this is a test environment
  bool get isTest => this == Environment.test;

  /// Returns the name of the environment
  String get name {
    switch (this) {
      case Environment.dev:
        return 'dev';
      case Environment.staging:
        return 'staging';
      case Environment.prod:
        return 'prod';
      case Environment.test:
        return 'test';
    }
  }
}
