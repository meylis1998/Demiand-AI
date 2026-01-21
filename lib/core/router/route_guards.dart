import 'package:demiand_ai/core/di/injection.dart';
import 'package:demiand_ai/core/router/route_names.dart';
import 'package:demiand_ai/core/services/secure_storage.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Guard that requires authentication
class AuthGuard {
  /// Checks if the user is authenticated
  static Future<String?> redirect(
    BuildContext context,
    GoRouterState state,
  ) async {
    final storage = getIt<SecureStorage>();
    final token = await storage.getAccessToken();
    final isAuthenticated = token != null;

    final isAuthRoute = state.matchedLocation.startsWith('/auth');
    final isSplashRoute = state.matchedLocation == RouteNames.splash;

    // Allow splash route
    if (isSplashRoute) return null;

    // Redirect to login if not authenticated and not on auth route
    if (!isAuthenticated && !isAuthRoute) {
      final redirect = Uri.encodeComponent(state.matchedLocation);
      return '${RouteNames.login}?redirect=$redirect';
    }

    // Redirect to home if authenticated and on auth route
    if (isAuthenticated && isAuthRoute) {
      final redirect = state.uri.queryParameters['redirect'];
      return redirect ?? RouteNames.home;
    }

    return null;
  }
}

/// Guard that requires guest (unauthenticated) access
class GuestGuard {
  /// Checks if the user is a guest
  static Future<String?> redirect(
    BuildContext context,
    GoRouterState state,
  ) async {
    final storage = getIt<SecureStorage>();
    final token = await storage.getAccessToken();
    final isAuthenticated = token != null;

    // Redirect to home if already authenticated
    if (isAuthenticated) {
      return RouteNames.home;
    }

    return null;
  }
}

/// Guard that checks feature flags
class FeatureGuard {
  /// Creates a FeatureGuard
  const FeatureGuard(this.featureKey, this.fallbackRoute);

  /// The feature flag key to check
  final String featureKey;

  /// Route to redirect to if feature is disabled
  final String fallbackRoute;

  /// Checks if the feature is enabled
  String? redirect(BuildContext context, GoRouterState state) {
    // TODO: Implement feature flag check
    // final isEnabled = FeatureFlags.isEnabled(featureKey);
    // if (!isEnabled) return fallbackRoute;
    return null;
  }
}
