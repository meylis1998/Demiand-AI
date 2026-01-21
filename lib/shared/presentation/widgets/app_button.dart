import 'package:demiand_ai/core/theme/app_colors.dart';
import 'package:demiand_ai/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

/// Button variants
enum AppButtonVariant {
  /// Primary filled button
  primary,

  /// Secondary outlined button
  secondary,

  /// Text-only button
  text,

  /// Danger/destructive button
  danger,
}

/// Button sizes
enum AppButtonSize {
  /// Small button
  small,

  /// Medium button (default)
  medium,

  /// Large button
  large,
}

/// A customizable app button
class AppButton extends StatelessWidget {
  /// Creates an AppButton
  const AppButton({
    required this.label, required this.onPressed, super.key,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.medium,
    this.icon,
    this.iconPosition = IconPosition.leading,
    this.isLoading = false,
    this.isExpanded = false,
    this.isDisabled = false,
  });

  /// Button label
  final String label;

  /// Press callback
  final VoidCallback? onPressed;

  /// Button variant
  final AppButtonVariant variant;

  /// Button size
  final AppButtonSize size;

  /// Optional icon
  final IconData? icon;

  /// Icon position
  final IconPosition iconPosition;

  /// Whether the button is in loading state
  final bool isLoading;

  /// Whether the button should expand to full width
  final bool isExpanded;

  /// Whether the button is disabled
  final bool isDisabled;

  double get _height {
    switch (size) {
      case AppButtonSize.small:
        return AppSpacing.buttonHeightSm;
      case AppButtonSize.medium:
        return AppSpacing.buttonHeightMd;
      case AppButtonSize.large:
        return AppSpacing.buttonHeightLg;
    }
  }

  double get _fontSize {
    switch (size) {
      case AppButtonSize.small:
        return 14;
      case AppButtonSize.medium:
        return 16;
      case AppButtonSize.large:
        return 18;
    }
  }

  double get _iconSize {
    switch (size) {
      case AppButtonSize.small:
        return 18;
      case AppButtonSize.medium:
        return 20;
      case AppButtonSize.large:
        return 24;
    }
  }

  EdgeInsets get _padding {
    switch (size) {
      case AppButtonSize.small:
        return const EdgeInsets.symmetric(horizontal: 12, vertical: 8);
      case AppButtonSize.medium:
        return const EdgeInsets.symmetric(horizontal: 16, vertical: 12);
      case AppButtonSize.large:
        return const EdgeInsets.symmetric(horizontal: 24, vertical: 16);
    }
  }

  @override
  Widget build(BuildContext context) {
    final effectiveOnPressed = isDisabled || isLoading ? null : onPressed;

    final child = _buildContent();

    switch (variant) {
      case AppButtonVariant.primary:
        return SizedBox(
          height: _height,
          width: isExpanded ? double.infinity : null,
          child: ElevatedButton(
            onPressed: effectiveOnPressed,
            style: ElevatedButton.styleFrom(
              padding: _padding,
              textStyle: TextStyle(fontSize: _fontSize),
            ),
            child: child,
          ),
        );

      case AppButtonVariant.secondary:
        return SizedBox(
          height: _height,
          width: isExpanded ? double.infinity : null,
          child: OutlinedButton(
            onPressed: effectiveOnPressed,
            style: OutlinedButton.styleFrom(
              padding: _padding,
              textStyle: TextStyle(fontSize: _fontSize),
            ),
            child: child,
          ),
        );

      case AppButtonVariant.text:
        return SizedBox(
          height: _height,
          width: isExpanded ? double.infinity : null,
          child: TextButton(
            onPressed: effectiveOnPressed,
            style: TextButton.styleFrom(
              padding: _padding,
              textStyle: TextStyle(fontSize: _fontSize),
            ),
            child: child,
          ),
        );

      case AppButtonVariant.danger:
        return SizedBox(
          height: _height,
          width: isExpanded ? double.infinity : null,
          child: ElevatedButton(
            onPressed: effectiveOnPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: AppColors.white,
              padding: _padding,
              textStyle: TextStyle(fontSize: _fontSize),
            ),
            child: child,
          ),
        );
    }
  }

  Widget _buildContent() {
    if (isLoading) {
      return SizedBox(
        width: _iconSize,
        height: _iconSize,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(
            variant == AppButtonVariant.primary ||
                    variant == AppButtonVariant.danger
                ? AppColors.white
                : AppColors.primary,
          ),
        ),
      );
    }

    if (icon == null) {
      return Text(label);
    }

    final iconWidget = Icon(icon, size: _iconSize);
    final gap = SizedBox(width: size == AppButtonSize.small ? 4 : 8);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: iconPosition == IconPosition.leading
          ? [iconWidget, gap, Text(label)]
          : [Text(label), gap, iconWidget],
    );
  }
}

/// Icon position in button
enum IconPosition {
  /// Icon before label
  leading,

  /// Icon after label
  trailing,
}
