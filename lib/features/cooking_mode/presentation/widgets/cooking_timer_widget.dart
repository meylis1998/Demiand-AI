import 'package:demiand_ai/features/cooking_mode/domain/entities/cooking_session.dart';
import 'package:flutter/material.dart';

/// Widget displaying a cooking timer
class CookingTimerWidget extends StatelessWidget {
  /// Creates a CookingTimerWidget
  const CookingTimerWidget({
    required this.timer,
    this.onPause,
    this.onResume,
    this.onCancel,
    this.onTap,
    super.key,
  });

  /// The timer to display
  final CookingTimer timer;

  /// Callback when pause is pressed
  final VoidCallback? onPause;

  /// Callback when resume is pressed
  final VoidCallback? onResume;

  /// Callback when cancel is pressed
  final VoidCallback? onCancel;

  /// Callback when timer is tapped
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final isComplete = timer.isComplete;
    final progress = timer.progress;

    return Card(
      clipBehavior: Clip.antiAlias,
      color: isComplete
          ? colorScheme.errorContainer
          : colorScheme.surfaceContainerHighest,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  // Timer icon with animation
                  _AnimatedTimerIcon(
                    isRunning: timer.isRunning && !isComplete,
                    isComplete: isComplete,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      timer.label,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (onCancel != null)
                    IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: onCancel,
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 24,
                        minHeight: 24,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),

              // Time display
              Center(
                child: Text(
                  timer.formattedTime,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontFamily: 'monospace',
                    color: isComplete
                        ? colorScheme.error
                        : colorScheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // Progress bar
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: colorScheme.surfaceContainerLow,
                  valueColor: AlwaysStoppedAnimation(
                    isComplete
                        ? colorScheme.error
                        : colorScheme.primary,
                  ),
                  minHeight: 6,
                ),
              ),
              const SizedBox(height: 8),

              // Controls
              if (!isComplete)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (timer.isRunning && onPause != null)
                      IconButton.filled(
                        onPressed: onPause,
                        icon: const Icon(Icons.pause),
                        tooltip: 'Pause',
                      )
                    else if (!timer.isRunning && onResume != null)
                      IconButton.filled(
                        onPressed: onResume,
                        icon: const Icon(Icons.play_arrow),
                        tooltip: 'Resume',
                      ),
                  ],
                )
              else
                Center(
                  child: Text(
                    'Time\'s up!',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: colorScheme.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnimatedTimerIcon extends StatefulWidget {
  const _AnimatedTimerIcon({
    required this.isRunning,
    required this.isComplete,
  });

  final bool isRunning;
  final bool isComplete;

  @override
  State<_AnimatedTimerIcon> createState() => _AnimatedTimerIconState();
}

class _AnimatedTimerIconState extends State<_AnimatedTimerIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    );
    if (widget.isRunning) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(_AnimatedTimerIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isRunning && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.isRunning && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (widget.isComplete) {
      return Icon(
        Icons.alarm_on,
        color: colorScheme.error,
        size: 20,
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Icon(
          Icons.timer,
          color: widget.isRunning
              ? Color.lerp(
                  colorScheme.primary,
                  colorScheme.primary.withOpacity(0.5),
                  _controller.value,
                )
              : colorScheme.onSurfaceVariant,
          size: 20,
        );
      },
    );
  }
}

/// Compact timer chip for displaying in lists
class CookingTimerChip extends StatelessWidget {
  /// Creates a CookingTimerChip
  const CookingTimerChip({
    required this.timer,
    this.onTap,
    super.key,
  });

  /// The timer
  final CookingTimer timer;

  /// Callback when tapped
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isComplete = timer.isComplete;

    return ActionChip(
      avatar: Icon(
        isComplete ? Icons.alarm_on : Icons.timer,
        size: 16,
        color: isComplete ? colorScheme.error : null,
      ),
      label: Text(
        '${timer.label}: ${timer.formattedTime}',
        style: TextStyle(
          color: isComplete ? colorScheme.error : null,
        ),
      ),
      onPressed: onTap,
      backgroundColor: isComplete
          ? colorScheme.errorContainer
          : null,
    );
  }
}
