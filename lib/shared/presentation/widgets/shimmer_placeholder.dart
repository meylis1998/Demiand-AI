import 'package:demiand_ai/core/theme/app_colors.dart';
import 'package:demiand_ai/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// A shimmer loading placeholder
class ShimmerPlaceholder extends StatelessWidget {
  /// Creates a ShimmerPlaceholder
  const ShimmerPlaceholder({
    super.key,
    this.width,
    this.height,
    this.borderRadius,
    this.child,
  });

  /// Width of the placeholder
  final double? width;

  /// Height of the placeholder
  final double? height;

  /// Border radius of the placeholder
  final BorderRadius? borderRadius;

  /// Optional child widget to shimmer
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Shimmer.fromColors(
      baseColor: isDark ? AppColors.shimmerBaseDark : AppColors.shimmerBase,
      highlightColor:
          isDark ? AppColors.shimmerHighlightDark : AppColors.shimmerHighlight,
      child: child ??
          Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: borderRadius ?? AppSpacing.borderRadiusSm,
            ),
          ),
    );
  }
}

/// A shimmer loading list item
class ShimmerListItem extends StatelessWidget {
  /// Creates a ShimmerListItem
  const ShimmerListItem({
    super.key,
    this.hasImage = true,
    this.imageSize = 60,
    this.lines = 2,
  });

  /// Whether to show image placeholder
  final bool hasImage;

  /// Size of the image placeholder
  final double imageSize;

  /// Number of text lines
  final int lines;

  @override
  Widget build(BuildContext context) {
    return ShimmerPlaceholder(
      child: Padding(
        padding: AppSpacing.paddingMd,
        child: Row(
          children: [
            if (hasImage) ...[
              Container(
                width: imageSize,
                height: imageSize,
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  borderRadius: AppSpacing.borderRadiusSm,
                ),
              ),
              AppSpacing.gapHorizontalMd,
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: List.generate(lines, (index) {
                  return Padding(
                    padding: EdgeInsets.only(
                      bottom: index < lines - 1 ? 8 : 0,
                    ),
                    child: Container(
                      height: 14,
                      width: index == 0
                          ? double.infinity
                          : MediaQuery.of(context).size.width * 0.5,
                      decoration: const BoxDecoration(
                        color: AppColors.white,
                        borderRadius: AppSpacing.borderRadiusXs,
                      ),
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A shimmer loading grid
class ShimmerGrid extends StatelessWidget {
  /// Creates a ShimmerGrid
  const ShimmerGrid({
    super.key,
    this.itemCount = 6,
    this.crossAxisCount = 2,
    this.aspectRatio = 1,
  });

  /// Number of items to show
  final int itemCount;

  /// Number of columns
  final int crossAxisCount;

  /// Aspect ratio of each item
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: AppSpacing.screenPadding,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: AppSpacing.md,
        crossAxisSpacing: AppSpacing.md,
        childAspectRatio: aspectRatio,
      ),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        return const ShimmerPlaceholder(
          borderRadius: AppSpacing.borderRadiusMd,
        );
      },
    );
  }
}

/// A shimmer card placeholder
class ShimmerCard extends StatelessWidget {
  /// Creates a ShimmerCard
  const ShimmerCard({
    super.key,
    this.height = 200,
  });

  /// Height of the card
  final double height;

  @override
  Widget build(BuildContext context) {
    return ShimmerPlaceholder(
      child: Container(
        height: height,
        margin: AppSpacing.paddingHorizontalMd,
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: AppSpacing.borderRadiusMd,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image area
            Expanded(
              flex: 3,
              child: Container(
                decoration: const BoxDecoration(
                  color: AppColors.grey200,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(AppSpacing.radiusMd),
                  ),
                ),
              ),
            ),
            // Content area
            Expanded(
              flex: 2,
              child: Padding(
                padding: AppSpacing.paddingMd,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Container(
                      height: 16,
                      width: double.infinity,
                      color: AppColors.grey200,
                    ),
                    Container(
                      height: 12,
                      width: 150,
                      color: AppColors.grey200,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
