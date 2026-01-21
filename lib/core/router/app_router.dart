import 'dart:async';

import 'package:demiand_ai/core/di/injection.dart';
import 'package:demiand_ai/core/router/route_names.dart';
import 'package:demiand_ai/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:demiand_ai/features/auth/presentation/bloc/auth_state.dart';
import 'package:demiand_ai/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:demiand_ai/features/auth/presentation/pages/login_page.dart';
import 'package:demiand_ai/features/auth/presentation/pages/register_page.dart';
import 'package:demiand_ai/features/profile/presentation/pages/profile_page.dart';
import 'package:demiand_ai/features/profile/presentation/pages/settings_page.dart';
import 'package:demiand_ai/features/recipes/presentation/bloc/recipe_list_bloc.dart';
import 'package:demiand_ai/features/recipes/presentation/cubit/recipe_detail_cubit.dart';
import 'package:demiand_ai/features/recipes/presentation/pages/recipe_detail_page.dart';
import 'package:demiand_ai/features/recipes/presentation/pages/recipe_list_page.dart';
import 'package:demiand_ai/features/ai_assistant/presentation/pages/ai_chat_page.dart';
import 'package:demiand_ai/features/demigram/presentation/pages/feed_page.dart';
import 'package:demiand_ai/features/shop/presentation/pages/shop_page.dart';
import 'package:demiand_ai/shared/presentation/pages/error_page.dart';
import 'package:demiand_ai/shared/presentation/pages/splash_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Root navigator key
final rootNavigatorKey = GlobalKey<NavigatorState>();

/// Shell navigator key for bottom navigation
final shellNavigatorKey = GlobalKey<NavigatorState>();

/// Application router configuration
class AppRouter {
  /// Creates an AppRouter
  AppRouter({required AuthBloc authBloc}) : _authBloc = authBloc;

  final AuthBloc _authBloc;

  /// GoRouter instance
  late final GoRouter router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: RouteNames.splash,
    debugLogDiagnostics: true,
    routes: _routes,
    errorBuilder: _errorBuilder,
    redirect: _redirect,
    refreshListenable: GoRouterRefreshStream(_authBloc.stream),
  );

  /// All application routes
  List<RouteBase> get _routes => [
        // Splash route
        GoRoute(
          path: RouteNames.splash,
          name: RouteNames.splash,
          builder: (context, state) => const SplashPage(),
        ),

        // Auth routes
        GoRoute(
          path: RouteNames.login,
          name: RouteNames.login,
          builder: (context, state) => const LoginPage(),
        ),
        GoRoute(
          path: RouteNames.register,
          name: RouteNames.register,
          builder: (context, state) => const RegisterPage(),
        ),
        GoRoute(
          path: RouteNames.forgotPassword,
          name: RouteNames.forgotPassword,
          builder: (context, state) => const ForgotPasswordPage(),
        ),

        // Main shell with bottom navigation
        ShellRoute(
          navigatorKey: shellNavigatorKey,
          builder: (context, state, child) {
            return _MainScaffold(child: child);
          },
          routes: [
            // Home / Recipes
            GoRoute(
              path: RouteNames.home,
              name: RouteNames.home,
              builder: (context, state) => BlocProvider(
                create: (_) => getIt<RecipeListBloc>(),
                child: const RecipeListPage(),
              ),
              routes: [
                GoRoute(
                  path: 'recipes/:recipeId',
                  name: RouteNames.recipeDetail,
                  builder: (context, state) {
                    final recipeId = state.pathParameters['recipeId']!;
                    return BlocProvider(
                      create: (_) => getIt<RecipeDetailCubit>(),
                      child: RecipeDetailPage(recipeId: recipeId),
                    );
                  },
                ),
              ],
            ),

            // Devices
            GoRoute(
              path: RouteNames.devices,
              name: RouteNames.devices,
              builder: (context, state) =>
                  const Placeholder(), // DeviceListPage
              routes: [
                GoRoute(
                  path: ':deviceId',
                  name: RouteNames.deviceDetail,
                  builder: (context, state) {
                    final deviceId = state.pathParameters['deviceId']!;
                    return Placeholder(key: ValueKey(deviceId));
                  },
                ),
              ],
            ),

            // AI Assistant
            GoRoute(
              path: RouteNames.aiAssistant,
              name: RouteNames.aiAssistant,
              builder: (context, state) => const AiChatPage(),
            ),

            // Demigram (Social)
            GoRoute(
              path: RouteNames.demigram,
              name: RouteNames.demigram,
              builder: (context, state) => const FeedPage(),
              routes: [
                GoRoute(
                  path: 'posts/:postId',
                  name: RouteNames.postDetail,
                  builder: (context, state) {
                    final postId = state.pathParameters['postId']!;
                    return Placeholder(key: ValueKey(postId));
                  },
                ),
              ],
            ),

            // Shop
            GoRoute(
              path: RouteNames.shop,
              name: RouteNames.shop,
              builder: (context, state) => const ShopPage(),
              routes: [
                GoRoute(
                  path: 'products/:productId',
                  name: RouteNames.productDetail,
                  builder: (context, state) {
                    final productId = state.pathParameters['productId']!;
                    return Placeholder(key: ValueKey(productId));
                  },
                ),
              ],
            ),

            // Profile
            GoRoute(
              path: RouteNames.profile,
              name: RouteNames.profile,
              builder: (context, state) => const ProfilePage(),
              routes: [
                GoRoute(
                  path: 'settings',
                  name: RouteNames.settings,
                  builder: (context, state) => const SettingsPage(),
                ),
              ],
            ),
          ],
        ),
      ];

  /// Error page builder
  Widget _errorBuilder(BuildContext context, GoRouterState state) {
    return ErrorPage(error: state.error?.toString());
  }

  /// Routes that don't require authentication
  static const _publicRoutes = [
    RouteNames.splash,
    RouteNames.login,
    RouteNames.register,
    RouteNames.forgotPassword,
  ];

  /// Check if a route is a public route (no auth required)
  bool _isPublicRoute(String location) {
    return _publicRoutes.any((route) => location.startsWith(route));
  }

  /// Check if a route is an auth route (login, register, etc.)
  bool _isAuthRoute(String location) {
    return location.startsWith('/auth');
  }

  /// Global redirect logic
  String? _redirect(BuildContext context, GoRouterState state) {
    final authState = _authBloc.state;
    final location = state.matchedLocation;

    // Don't redirect while on splash - let splash handle initial navigation
    if (location == RouteNames.splash) {
      return null;
    }

    // Still checking auth status - stay on current route
    if (authState.status == AuthStatus.unknown ||
        authState.status == AuthStatus.loading) {
      return null;
    }

    final isAuthenticated = authState.isAuthenticated;
    final isAuthRoute = _isAuthRoute(location);
    final isPublicRoute = _isPublicRoute(location);

    // Not authenticated and trying to access protected route
    if (!isAuthenticated && !isPublicRoute) {
      // Save intended destination for post-login redirect
      final redirectUri = Uri.encodeComponent(location);
      return '${RouteNames.login}?redirect=$redirectUri';
    }

    // Authenticated and trying to access auth routes (login, register, etc.)
    if (isAuthenticated && isAuthRoute) {
      // Redirect to intended destination or home
      final redirect = state.uri.queryParameters['redirect'];
      if (redirect != null) {
        return Uri.decodeComponent(redirect);
      }
      return RouteNames.home;
    }

    return null;
  }
}

/// Converts a Stream into a Listenable for GoRouter refresh
class GoRouterRefreshStream extends ChangeNotifier {
  /// Creates a GoRouterRefreshStream
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

/// Main scaffold with bottom navigation
class _MainScaffold extends StatelessWidget {
  const _MainScaffold({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _calculateSelectedIndex(context),
        onDestinationSelected: (index) => _onItemTapped(context, index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.restaurant_menu_outlined),
            selectedIcon: Icon(Icons.restaurant_menu),
            label: 'Recipes',
          ),
          NavigationDestination(
            icon: Icon(Icons.devices_outlined),
            selectedIcon: Icon(Icons.devices),
            label: 'Devices',
          ),
          NavigationDestination(
            icon: Icon(Icons.smart_toy_outlined),
            selectedIcon: Icon(Icons.smart_toy),
            label: 'AI',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outlined),
            selectedIcon: Icon(Icons.people),
            label: 'Social',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_bag_outlined),
            selectedIcon: Icon(Icons.shopping_bag),
            label: 'Shop',
          ),
        ],
      ),
    );
  }

  int _calculateSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    if (location.startsWith(RouteNames.devices)) return 1;
    if (location.startsWith(RouteNames.aiAssistant)) return 2;
    if (location.startsWith(RouteNames.demigram)) return 3;
    if (location.startsWith(RouteNames.shop)) return 4;
    return 0;
  }

  void _onItemTapped(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.goNamed(RouteNames.home);
      case 1:
        context.goNamed(RouteNames.devices);
      case 2:
        context.goNamed(RouteNames.aiAssistant);
      case 3:
        context.goNamed(RouteNames.demigram);
      case 4:
        context.goNamed(RouteNames.shop);
    }
  }
}
