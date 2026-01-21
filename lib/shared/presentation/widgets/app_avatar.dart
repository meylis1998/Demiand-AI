import 'package:cached_network_image/cached_network_image.dart';
import 'package:demiand_ai/core/theme/app_colors.dart';
import 'package:demiand_ai/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

/// A customizable avatar widget
class AppAvatar extends StatelessWidget {
  /// Creates an AppAvatar
  const AppAvatar({
    super.key,
    this.imageUrl,
    this.name,
    this.size = AppSpacing.avatarMd,
    this.backgroundColor,
    this.borderColor,
    this.borderWidth = 0,
    this.onTap,
  });

  /// Extra small avatar
  const AppAvatar.xs({
    super.key,
    this.imageUrl,
    this.name,
    this.backgroundColor,
    this.borderColor,
    this.borderWidth = 0,
    this.onTap,
  }) : size = AppSpacing.avatarXs;

  /// Small avatar
  const AppAvatar.sm({
    super.key,
    this.imageUrl,
    this.name,
    this.backgroundColor,
    this.borderColor,
    this.borderWidth = 0,
    this.onTap,
  }) : size = AppSpacing.avatarSm;

  /// Medium avatar (default)
  const AppAvatar.md({
    super.key,
    this.imageUrl,
    this.name,
    this.backgroundColor,
    this.borderColor,
    this.borderWidth = 0,
    this.onTap,
  }) : size = AppSpacing.avatarMd;

  /// Large avatar
  const AppAvatar.lg({
    super.key,
    this.imageUrl,
    this.name,
    this.backgroundColor,
    this.borderColor,
    this.borderWidth = 0,
    this.onTap,
  }) : size = AppSpacing.avatarLg;

  /// Extra large avatar
  const AppAvatar.xl({
    super.key,
    this.imageUrl,
    this.name,
    this.backgroundColor,
    this.borderColor,
    this.borderWidth = 0,
    this.onTap,
  }) : size = AppSpacing.avatarXl;

  /// URL of the avatar image
  final String? imageUrl;

  /// Name to generate initials from
  final String? name;

  /// Size of the avatar
  final double size;

  /// Background color for initials
  final Color? backgroundColor;

  /// Border color
  final Color? borderColor;

  /// Border width
  final double borderWidth;

  /// Tap callback
  final VoidCallback? onTap;

  String get _initials {
    if (name == null || name!.isEmpty) return '?';
    final parts = name!.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return name!.substring(0, name!.length.clamp(0, 2)).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final avatar = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: backgroundColor ?? AppColors.primary.withValues(alpha: 0.1),
        border: borderWidth > 0
            ? Border.all(
                color: borderColor ?? AppColors.primary,
                width: borderWidth,
              )
            : null,
      ),
      child: ClipOval(
        child: imageUrl != null && imageUrl!.isNotEmpty
            ? CachedNetworkImage(
                imageUrl: imageUrl!,
                fit: BoxFit.cover,
                placeholder: (_, __) => _buildInitials(context),
                errorWidget: (_, __, ___) => _buildInitials(context),
              )
            : _buildInitials(context),
      ),
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: avatar,
      );
    }

    return avatar;
  }

  Widget _buildInitials(BuildContext context) {
    return Center(
      child: Text(
        _initials,
        style: TextStyle(
          fontSize: size * 0.4,
          fontWeight: FontWeight.bold,
          color: AppColors.primary,
        ),
      ),
    );
  }
}
