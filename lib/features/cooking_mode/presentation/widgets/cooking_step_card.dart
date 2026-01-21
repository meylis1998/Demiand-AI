import 'package:demiand_ai/features/recipes/domain/entities/recipe.dart';
import 'package:flutter/material.dart';

/// Card widget displaying a cooking step
class CookingStepCard extends StatelessWidget {
  /// Creates a CookingStepCard
  const CookingStepCard({
    required this.step,
    required this.stepNumber,
    required this.totalSteps,
    this.onExecuteAction,
    this.isExecutingAction = false,
    this.hasConnectedDevice = false,
    super.key,
  });

  /// The recipe step
  final RecipeStep step;

  /// Current step number (1-based)
  final int stepNumber;

  /// Total number of steps
  final int totalSteps;

  /// Callback for executing device action
  final VoidCallback? onExecuteAction;

  /// Whether action is being executed
  final bool isExecutingAction;

  /// Whether a compatible device is connected
  final bool hasConnectedDevice;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Step header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    'Step $stepNumber of $totalSteps',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Spacer(),
                if (step.duration != null) ...[
                  Icon(
                    Icons.timer_outlined,
                    size: 16,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _formatDuration(step.duration!),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),

            // Step instruction
            Text(
              step.instruction,
              style: theme.textTheme.bodyLarge?.copyWith(
                height: 1.5,
              ),
            ),

            // Device action
            if (step.deviceAction != null) ...[
              const SizedBox(height: 16),
              _DeviceActionSection(
                deviceAction: step.deviceAction!,
                onExecute: onExecuteAction,
                isExecuting: isExecutingAction,
                hasDevice: hasConnectedDevice,
              ),
            ],

          ],
        ),
      ),
    );
  }

  String _formatDuration(int seconds) {
    if (seconds < 60) return '${seconds}s';
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    if (remainingSeconds == 0) return '${minutes}min';
    return '${minutes}min ${remainingSeconds}s';
  }
}

class _DeviceActionSection extends StatelessWidget {
  const _DeviceActionSection({
    required this.deviceAction,
    this.onExecute,
    this.isExecuting = false,
    this.hasDevice = false,
  });

  final DeviceAction deviceAction;
  final VoidCallback? onExecute;
  final bool isExecuting;
  final bool hasDevice;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer.withOpacity(0.5),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: colorScheme.secondary.withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.devices,
                size: 20,
                color: colorScheme.secondary,
              ),
              const SizedBox(width: 8),
              Text(
                'Smart Device Action',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colorScheme.secondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${deviceAction.deviceType}: ${deviceAction.action}',
            style: theme.textTheme.bodyMedium,
          ),
          if (deviceAction.temperature != null) ...[
            const SizedBox(height: 4),
            Text(
              'Temperature: ${deviceAction.temperature}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          if (deviceAction.duration != null) ...[
            const SizedBox(height: 4),
            Text(
              'Duration: ${_formatDuration(deviceAction.duration!)}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: hasDevice && !isExecuting ? onExecute : null,
              icon: isExecuting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.play_arrow),
              label: Text(
                hasDevice
                    ? (isExecuting ? 'Executing...' : 'Execute on Device')
                    : 'Connect Device First',
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDuration(int seconds) {
    if (seconds < 60) return '${seconds}s';
    final minutes = seconds ~/ 60;
    return '${minutes}min';
  }
}
