import 'package:demiand_ai/core/config/app_config.dart';
import 'package:flutter/foundation.dart';

/// Service for tracking analytics events
class AnalyticsService {
  /// Creates an AnalyticsService
  AnalyticsService(this._config);

  final AppConfig _config;

  /// Initializes the analytics service
  Future<void> initialize() async {
    if (!_config.enableAnalytics) {
      if (kDebugMode) {
        debugPrint('Analytics disabled for this environment');
      }
      return;
    }

    // Initialize analytics provider (e.g., Firebase Analytics)
    if (kDebugMode) {
      debugPrint('Analytics initialized');
    }
  }

  /// Tracks a screen view
  Future<void> trackScreen(String screenName, {Map<String, dynamic>? params}) async {
    if (!_config.enableAnalytics) return;

    if (kDebugMode) {
      debugPrint('Screen: $screenName, params: $params');
    }

    // Send to analytics provider
  }

  /// Tracks a custom event
  Future<void> trackEvent(
    String eventName, {
    Map<String, dynamic>? params,
  }) async {
    if (!_config.enableAnalytics) return;

    if (kDebugMode) {
      debugPrint('Event: $eventName, params: $params');
    }

    // Send to analytics provider
  }

  /// Sets user properties
  Future<void> setUserProperties(Map<String, dynamic> properties) async {
    if (!_config.enableAnalytics) return;

    if (kDebugMode) {
      debugPrint('User properties: $properties');
    }

    // Set user properties
  }

  /// Sets the user ID
  Future<void> setUserId(String? userId) async {
    if (!_config.enableAnalytics) return;

    if (kDebugMode) {
      debugPrint('User ID: $userId');
    }

    // Set user ID
  }

  /// Resets analytics data (e.g., on logout)
  Future<void> reset() async {
    if (!_config.enableAnalytics) return;

    // Reset analytics
    if (kDebugMode) {
      debugPrint('Analytics reset');
    }
  }
}

/// Analytics event names
abstract class AnalyticsEvents {
  // Auth events
  static const String login = 'login';
  static const String logout = 'logout';
  static const String signUp = 'sign_up';

  // Recipe events
  static const String viewRecipe = 'view_recipe';
  static const String startCooking = 'start_cooking';
  static const String completeCooking = 'complete_cooking';
  static const String saveRecipe = 'save_recipe';
  static const String shareRecipe = 'share_recipe';

  // Device events
  static const String connectDevice = 'connect_device';
  static const String disconnectDevice = 'disconnect_device';
  static const String sendCommand = 'send_device_command';

  // Social events
  static const String createPost = 'create_post';
  static const String likePost = 'like_post';
  static const String commentPost = 'comment_post';
  static const String followUser = 'follow_user';

  // Shop events
  static const String viewProduct = 'view_product';
  static const String addToCart = 'add_to_cart';
  static const String purchase = 'purchase';
  static const String addToWishlist = 'add_to_wishlist';

  // AI events
  static const String askAi = 'ask_ai';
  static const String aiSuggestion = 'ai_suggestion';
}
