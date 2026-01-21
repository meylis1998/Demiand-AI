import 'package:flutter/material.dart';

/// Widget displaying suggested prompts
class SuggestedPrompts extends StatelessWidget {
  /// Creates a SuggestedPrompts widget
  const SuggestedPrompts({
    required this.prompts,
    required this.onPromptTap,
    super.key,
  });

  /// List of suggested prompts
  final List<String> prompts;

  /// Callback when a prompt is tapped
  final ValueChanged<String> onPromptTap;

  @override
  Widget build(BuildContext context) {
    if (prompts.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Suggestions',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: prompts
                .map(
                  (prompt) => ActionChip(
                    label: Text(
                      prompt,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onPressed: () => onPromptTap(prompt),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}
