import 'package:demiand_ai/core/theme/app_colors.dart';
import 'package:demiand_ai/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

/// Widget for displaying empty states
class EmptyStateWidget extends StatelessWidget {
  /// Creates an EmptyStateWidget
  const EmptyStateWidget({
    required this.message, super.key,
    this.icon,
    this.title,
    this.actionLabel,
    this.onAction,
  });

  /// Message to display
  final String message;

  /// Icon to display (defaults to inbox icon)
  final IconData? icon;

  /// Optional title
  final String? title;

  /// Label for action button
  final String? actionLabel;

  /// Callback for action button
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: AppSpacing.screenPadding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon
            Container(
              width: 100,
              height: 100,
              decoration: const BoxDecoration(
                color: AppColors.grey100,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon ?? Icons.inbox_outlined,
                size: 48,
                color: AppColors.grey400,
              ),
            ),
            AppSpacing.gapVerticalLg,

            // Title
            if (title != null) ...[
              Text(
                title!,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                textAlign: TextAlign.center,
              ),
              AppSpacing.gapVerticalSm,
            ],

            // Message
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondaryLight,
                  ),
              textAlign: TextAlign.center,
            ),

            // Action button
            if (actionLabel != null && onAction != null) ...[
              AppSpacing.gapVerticalLg,
              ElevatedButton(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
