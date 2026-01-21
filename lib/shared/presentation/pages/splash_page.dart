import 'package:demiand_ai/core/router/route_names.dart';
import 'package:demiand_ai/core/theme/app_colors.dart';
import 'package:demiand_ai/core/theme/app_spacing.dart';
import 'package:demiand_ai/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:demiand_ai/features/auth/presentation/bloc/auth_event.dart';
import 'package:demiand_ai/features/auth/presentation/bloc/auth_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Splash screen displayed during app initialization
class SplashPage extends StatefulWidget {
  /// Creates a SplashPage
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0, 0.5, curve: Curves.easeOut),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0, 0.5, curve: Curves.easeOut),
      ),
    );

    _controller.forward();

    // Check auth after animation completes
    Future.delayed(const Duration(seconds: 2), _checkAuth);
  }

  void _checkAuth() {
    if (!mounted) return;
    context.read<AuthBloc>().add(const AuthCheckRequested());
  }

  void _navigateBasedOnAuthState(AuthState state) {
    if (!mounted) return;

    if (state.status == AuthStatus.authenticated) {
      context.go(RouteNames.home);
    } else if (state.status == AuthStatus.unauthenticated) {
      context.go(RouteNames.login);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        // Navigate when auth check completes
        if (state.status == AuthStatus.authenticated ||
            state.status == AuthStatus.unauthenticated) {
          _navigateBasedOnAuthState(state);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.primary,
        body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return FadeTransition(
              opacity: _fadeAnimation,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: child,
              ),
            );
          },
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo placeholder
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: AppSpacing.borderRadiusXl,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.black.withValues(alpha: 0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.restaurant_menu,
                  size: 64,
                  color: AppColors.primary,
                ),
              ),
              AppSpacing.gapVerticalLg,
              const Text(
                'Demiand AI',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: AppColors.white,
                  letterSpacing: 1.2,
                ),
              ),
              AppSpacing.gapVerticalSm,
              const Text(
                'Smart Kitchen Assistant',
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.white,
                  letterSpacing: 0.5,
                ),
              ),
              AppSpacing.gapVerticalXl,
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.white),
                ),
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}
