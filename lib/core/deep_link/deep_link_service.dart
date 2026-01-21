import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:go_router/go_router.dart';

/// Service for handling deep links and universal links
class DeepLinkService {
  /// Creates a DeepLinkService
  DeepLinkService({required GoRouter router}) : _router = router;

  final GoRouter _router;
  final _appLinks = AppLinks();

  StreamSubscription<Uri>? _linkSubscription;

  /// Initialize deep link handling
  Future<void> initialize() async {
    // Handle initial link (app opened via deep link)
    try {
      final initialLink = await _appLinks.getInitialLink();
      if (initialLink != null) {
        _handleDeepLink(initialLink);
      }
    } catch (_) {
      // No initial link
    }

    // Handle links while app is running
    _linkSubscription = _appLinks.uriLinkStream.listen(
      _handleDeepLink,
      onError: (_) {
        // Ignore stream errors
      },
    );
  }

  /// Dispose of resources
  void dispose() {
    _linkSubscription?.cancel();
  }

  /// Handle incoming deep link
  void _handleDeepLink(Uri uri) {
    final path = _mapUriToPath(uri);
    if (path != null) {
      _router.go(path);
    }
  }

  /// Map URI to internal app path
  String? _mapUriToPath(Uri uri) {
    // Handle different URI schemes
    // App scheme: demiandai://
    // Universal links: https://demiand.ai/

    final pathSegments = uri.pathSegments;
    if (pathSegments.isEmpty) {
      return '/';
    }

    switch (pathSegments.first) {
      // Recipe links
      // demiandai://recipe/123 or https://demiand.ai/recipe/123
      case 'recipe':
      case 'recipes':
        if (pathSegments.length > 1) {
          return '/recipes/${pathSegments[1]}';
        }
        return '/';

      // Device links
      // demiandai://device/123 or https://demiand.ai/device/123
      case 'device':
      case 'devices':
        if (pathSegments.length > 1) {
          return '/devices/${pathSegments[1]}';
        }
        return '/devices';

      // Shop links
      // demiandai://product/123 or https://demiand.ai/product/123
      case 'product':
      case 'products':
        if (pathSegments.length > 1) {
          return '/shop/products/${pathSegments[1]}';
        }
        return '/shop';

      // Social post links
      // demiandai://post/123 or https://demiand.ai/post/123
      case 'post':
      case 'posts':
        if (pathSegments.length > 1) {
          return '/demigram/posts/${pathSegments[1]}';
        }
        return '/demigram';

      // Profile links
      // demiandai://profile or https://demiand.ai/profile
      case 'profile':
        return '/profile';

      // Settings
      // demiandai://settings or https://demiand.ai/settings
      case 'settings':
        return '/profile/settings';

      // AI Assistant
      // demiandai://assistant or https://demiand.ai/assistant
      case 'assistant':
      case 'ai':
        return '/assistant';

      // Cooking mode
      // demiandai://cook/123 or https://demiand.ai/cook/123
      case 'cook':
        if (pathSegments.length > 1) {
          // Recipe ID for cooking mode
          return '/recipes/${pathSegments[1]}?startCooking=true';
        }
        return '/';

      // Password reset
      // demiandai://reset-password?token=xxx
      case 'reset-password':
        final token = uri.queryParameters['token'];
        if (token != null) {
          return '/auth/reset-password?token=$token';
        }
        return '/auth/forgot-password';

      // Email verification
      // demiandai://verify-email?token=xxx
      case 'verify-email':
        final token = uri.queryParameters['token'];
        if (token != null) {
          return '/auth/verify-email?token=$token';
        }
        return '/';

      default:
        return null;
    }
  }

  /// Generate a shareable link for a recipe
  static String createRecipeLink(String recipeId) {
    return 'https://demiand.ai/recipe/$recipeId';
  }

  /// Generate a shareable link for a product
  static String createProductLink(String productId) {
    return 'https://demiand.ai/product/$productId';
  }

  /// Generate a shareable link for a post
  static String createPostLink(String postId) {
    return 'https://demiand.ai/post/$postId';
  }

  /// Generate a shareable link for a device
  static String createDeviceLink(String deviceId) {
    return 'https://demiand.ai/device/$deviceId';
  }

  /// Generate a cooking mode link
  static String createCookingLink(String recipeId) {
    return 'https://demiand.ai/cook/$recipeId';
  }
}
