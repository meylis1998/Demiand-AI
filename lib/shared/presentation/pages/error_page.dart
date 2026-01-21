import 'package:demiand_ai/core/router/route_names.dart';
import 'package:demiand_ai/core/theme/app_colors.dart';
import 'package:demiand_ai/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Error page displayed when navigation fails or route not found
class ErrorPage extends StatelessWidget {
  /// Creates an ErrorPage
  const ErrorPage({
    super.key,
    this.error,
  });

  /// Error message to display
  final String? error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: AppSpacing.screenPadding,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Error icon
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.error_outline,
                    size: 64,
                    color: AppColors.error,
                  ),
                ),
                AppSpacing.gapVerticalLg,

                // Title
                Text(
                  'Oops!',
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                AppSpacing.gapVerticalSm,

                // Subtitle
                Text(
                  'Something went wrong',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.textSecondaryLight,
                      ),
                ),
                AppSpacing.gapVerticalMd,

                // Error details
                if (error != null) ...[
                  Container(
                    padding: AppSpacing.paddingMd,
                    decoration: const BoxDecoration(
                      color: AppColors.grey100,
                      borderRadius: AppSpacing.borderRadiusSm,
                    ),
                    child: Text(
                      error!,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondaryLight,
                          ),
                    ),
                  ),
                  AppSpacing.gapVerticalLg,
                ],

                // Actions
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Go back button
                    if (context.canPop())
                      OutlinedButton.icon(
                        onPressed: () => context.pop(),
                        icon: const Icon(Icons.arrow_back),
                        label: const Text('Go Back'),
                      ),
                    if (context.canPop()) AppSpacing.gapHorizontalMd,

                    // Go home button
                    ElevatedButton.icon(
                      onPressed: () => context.go(RouteNames.home),
                      icon: const Icon(Icons.home),
                      label: const Text('Go Home'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
