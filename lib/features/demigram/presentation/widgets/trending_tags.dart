import 'package:flutter/material.dart';

/// Widget displaying trending tags
class TrendingTags extends StatelessWidget {
  /// Creates a TrendingTags widget
  const TrendingTags({
    required this.tags,
    required this.onTagTap,
    super.key,
  });

  /// List of tags
  final List<String> tags;

  /// Callback when a tag is tapped
  final ValueChanged<String> onTagTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              Icon(
                Icons.trending_up,
                size: 20,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                'Trending',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 40,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: tags.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final tag = tags[index];
              return ActionChip(
                label: Text('#$tag'),
                onPressed: () => onTagTap(tag),
              );
            },
          ),
        ),
        const Divider(height: 24),
      ],
    );
  }
}
