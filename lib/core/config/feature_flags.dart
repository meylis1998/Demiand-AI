/// Feature flags for controlling feature availability
class FeatureFlags {
  /// Private constructor
  const FeatureFlags._();

  /// Singleton instance
  static FeatureFlags? _instance;

  /// Feature flag values
  static final Map<String, bool> _flags = {};

  /// Gets the singleton instance
  static FeatureFlags get instance {
    _instance ??= const FeatureFlags._();
    return _instance!;
  }

  /// Initializes feature flags from remote config or defaults
  static void initialize(Map<String, bool> flags) {
    _flags
      ..clear()
      ..addAll(flags);
  }

  /// Checks if a feature is enabled
  static bool isEnabled(Feature feature) {
    return _flags[feature.key] ?? feature.defaultValue;
  }

  /// Updates a feature flag
  static void setFlag(Feature feature, {required bool enabled}) {
    _flags[feature.key] = enabled;
  }
}

/// Enumeration of available features
enum Feature {
  /// AI-powered recipe suggestions
  aiSuggestions('ai_suggestions', defaultValue: true),

  /// Social feed feature
  socialFeed('social_feed', defaultValue: true),

  /// IoT device integration
  iotDevices('iot_devices', defaultValue: true),

  /// E-commerce shop
  shop('shop', defaultValue: true),

  /// Cooking mode with timers
  cookingMode('cooking_mode', defaultValue: true),

  /// Voice commands
  voiceCommands('voice_commands', defaultValue: false),

  /// Dark mode
  darkMode('dark_mode', defaultValue: true),

  /// Offline mode
  offlineMode('offline_mode', defaultValue: true);

  const Feature(this.key, {required this.defaultValue});

  /// The unique key for this feature
  final String key;

  /// The default value if not configured
  final bool defaultValue;
}
