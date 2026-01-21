import 'package:demiand_ai/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// A customizable loading indicator widget
class LoadingIndicator extends StatelessWidget {
  /// Creates a LoadingIndicator
  const LoadingIndicator({
    super.key,
    this.size = 40,
    this.strokeWidth = 3,
    this.color,
    this.message,
  });

  /// Size of the indicator
  final double size;

  /// Stroke width of the circular indicator
  final double strokeWidth;

  /// Color of the indicator (defaults to primary)
  final Color? color;

  /// Optional message to display below the indicator
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              strokeWidth: strokeWidth,
              valueColor: AlwaysStoppedAnimation<Color>(
                color ?? Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
          if (message != null) ...[
            const SizedBox(height: 16),
            Text(
              message!,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondaryLight,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

/// Full-screen loading overlay
class LoadingOverlay extends StatelessWidget {
  /// Creates a LoadingOverlay
  const LoadingOverlay({
    required this.isLoading, required this.child, super.key,
    this.message,
    this.opacity = 0.5,
  });

  /// Whether to show the loading overlay
  final bool isLoading;

  /// Child widget
  final Widget child;

  /// Optional loading message
  final String? message;

  /// Background opacity
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isLoading)
          Positioned.fill(
            child: ColoredBox(
              color: Colors.black.withValues(alpha: opacity),
              child: LoadingIndicator(
                color: AppColors.white,
                message: message,
              ),
            ),
          ),
      ],
    );
  }
}
