import 'package:demiand_ai/features/cooking_mode/domain/entities/cooking_session.dart';
import 'package:demiand_ai/features/cooking_mode/presentation/cubit/cooking_mode_cubit.dart';
import 'package:demiand_ai/features/cooking_mode/presentation/cubit/cooking_mode_state.dart';
import 'package:demiand_ai/features/cooking_mode/presentation/widgets/connected_device_status.dart';
import 'package:demiand_ai/features/cooking_mode/presentation/widgets/cooking_step_card.dart';
import 'package:demiand_ai/features/cooking_mode/presentation/widgets/cooking_timer_widget.dart';
import 'package:demiand_ai/features/recipes/domain/entities/recipe.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Page for active cooking mode with step-by-step guidance
class CookingModePage extends StatelessWidget {
  /// Creates a CookingModePage
  const CookingModePage({
    required this.recipe,
    this.servings,
    super.key,
  });

  /// Recipe to cook
  final Recipe recipe;

  /// Optional custom servings
  final int? servings;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => context.read<CookingModeCubit>()
        ..startCooking(recipe: recipe, servings: servings),
      child: const _CookingModeView(),
    );
  }
}

class _CookingModeView extends StatelessWidget {
  const _CookingModeView();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CookingModeCubit, CookingModeState>(
      listener: (context, state) {
        if (state is CookingModeCompleted) {
          _showCompletionDialog(context, state.session);
        }
        if (state is CookingModeActive && state.message != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message!)),
          );
        }
      },
      builder: (context, state) {
        return switch (state) {
          CookingModeInitial() => const _InitialView(),
          CookingModeLoading() => const _LoadingView(),
          CookingModeActive() => _ActiveCookingView(state: state),
          CookingModeCompleted() => _CompletedView(session: state.session),
          CookingModeError() => _ErrorView(
              message: state.message,
              session: state.session,
            ),
        };
      },
    );
  }

  void _showCompletionDialog(BuildContext context, CookingSession session) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.celebration, size: 48, color: Colors.amber),
        title: const Text('Cooking Complete!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('You\'ve completed ${session.recipe.title}'),
            const SizedBox(height: 8),
            if (session.startedAt != null && session.completedAt != null)
              Text(
                'Total time: ${_formatDuration(
                  session.completedAt!.difference(session.startedAt!),
                )}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              context.pop();
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${minutes} minutes';
  }
}

class _InitialView extends StatelessWidget {
  const _InitialView();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text('Preparing cooking mode...'),
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Starting...')),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Setting up cooking session...'),
          ],
        ),
      ),
    );
  }
}

class _ActiveCookingView extends StatelessWidget {
  const _ActiveCookingView({required this.state});

  final CookingModeActive state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final session = state.session;
    final recipe = session.recipe;
    final isPaused = session.status == CookingSessionStatus.paused;

    return Scaffold(
      appBar: AppBar(
        title: Text(recipe.title),
        actions: [
          // Pause/Resume button
          IconButton(
            onPressed: () {
              if (isPaused) {
                context.read<CookingModeCubit>().resumeSession();
              } else {
                context.read<CookingModeCubit>().pauseSession();
              }
            },
            icon: Icon(isPaused ? Icons.play_arrow : Icons.pause),
            tooltip: isPaused ? 'Resume' : 'Pause',
          ),
          // More options
          PopupMenuButton(
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'timers',
                child: ListTile(
                  leading: Icon(Icons.timer),
                  title: Text('Manage Timers'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem(
                value: 'steps',
                child: ListTile(
                  leading: Icon(Icons.list),
                  title: Text('View All Steps'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem(
                value: 'cancel',
                child: ListTile(
                  leading: Icon(Icons.cancel, color: Colors.red),
                  title: Text('Cancel Cooking'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
            onSelected: (value) => _handleMenuAction(context, value),
          ),
        ],
      ),
      body: Column(
        children: [
          // Progress indicator
          LinearProgressIndicator(
            value: session.progress / 100,
            backgroundColor: colorScheme.surfaceContainerHighest,
          ),

          // Paused banner
          if (isPaused)
            Container(
              width: double.infinity,
              color: colorScheme.tertiaryContainer,
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.pause_circle,
                    size: 16,
                    color: colorScheme.onTertiaryContainer,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Session Paused',
                    style: TextStyle(color: colorScheme.onTertiaryContainer),
                  ),
                ],
              ),
            ),

          // Active timers
          if (session.activeTimers.isNotEmpty) ...[
            const SizedBox(height: 8),
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: session.activeTimers.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final timer = session.activeTimers[index];
                  return CookingTimerChip(
                    timer: timer,
                    onTap: () => _showTimerDetail(context, timer),
                  );
                },
              ),
            ),
          ],

          // Main content
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Current step
                  CookingStepCard(
                    step: session.currentStep,
                    stepNumber: session.currentStepIndex + 1,
                    totalSteps: recipe.steps.length,
                    onExecuteAction: () {
                      context.read<CookingModeCubit>().executeStepAction();
                    },
                    isExecutingAction: state.isExecutingAction,
                    hasConnectedDevice:
                        session.getDeviceForCurrentStep() != null,
                  ),

                  // Connected devices
                  ConnectedDeviceStatus(
                    connectedDevices: session.connectedDevices,
                    availableDevices: state.availableDevices,
                    onConnect: (device) {
                      context.read<CookingModeCubit>().connectDevice(device);
                    },
                    onDisconnect: (deviceId) {
                      context.read<CookingModeCubit>().disconnectDevice(deviceId);
                    },
                  ),

                  const SizedBox(height: 100), // Space for bottom bar
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _BottomNavigationBar(session: session),
    );
  }

  void _handleMenuAction(BuildContext context, String action) {
    switch (action) {
      case 'timers':
        _showTimersSheet(context);
      case 'steps':
        _showStepsSheet(context);
      case 'cancel':
        _confirmCancel(context);
    }
  }

  void _showTimerDetail(BuildContext context, CookingTimer timer) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: CookingTimerWidget(
          timer: timer,
          onPause: () {
            context.read<CookingModeCubit>().pauseTimer(timer.id);
            Navigator.pop(ctx);
          },
          onResume: () {
            context.read<CookingModeCubit>().resumeTimer(timer.id);
            Navigator.pop(ctx);
          },
          onCancel: () {
            context.read<CookingModeCubit>().cancelTimer(timer.id);
            Navigator.pop(ctx);
          },
        ),
      ),
    );
  }

  void _showTimersSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) {
          return _TimersSheet(
            timers: state.session.activeTimers,
            scrollController: scrollController,
            onAddTimer: () => _showAddTimerDialog(context),
          );
        },
      ),
    );
  }

  void _showAddTimerDialog(BuildContext context) {
    final labelController = TextEditingController();
    int minutes = 5;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add Timer'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: labelController,
                decoration: const InputDecoration(
                  labelText: 'Timer Label',
                  hintText: 'e.g., Boil pasta',
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Text('Duration: '),
                  IconButton(
                    onPressed: minutes > 1
                        ? () => setState(() => minutes--)
                        : null,
                    icon: const Icon(Icons.remove),
                  ),
                  Text('$minutes min'),
                  IconButton(
                    onPressed: () => setState(() => minutes++),
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final label = labelController.text.trim();
                if (label.isNotEmpty) {
                  context.read<CookingModeCubit>().startTimer(
                        label: label,
                        durationSeconds: minutes * 60,
                      );
                }
                Navigator.pop(ctx);
              },
              child: const Text('Start'),
            ),
          ],
        ),
      ),
    );
  }

  void _showStepsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) {
          return _StepsSheet(
            steps: state.session.recipe.steps,
            currentIndex: state.session.currentStepIndex,
            scrollController: scrollController,
            onStepTap: (index) {
              context.read<CookingModeCubit>().goToStep(index);
              Navigator.pop(ctx);
            },
          );
        },
      ),
    );
  }

  void _confirmCancel(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Cooking?'),
        content: const Text(
          'Are you sure you want to cancel this cooking session? '
          'Your progress will be lost.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Continue Cooking'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<CookingModeCubit>().cancelSession();
              context.pop();
            },
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Cancel Session'),
          ),
        ],
      ),
    );
  }
}

class _BottomNavigationBar extends StatelessWidget {
  const _BottomNavigationBar({required this.session});

  final CookingSession session;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 12,
        bottom: MediaQuery.of(context).padding.bottom + 12,
      ),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Previous button
          OutlinedButton.icon(
            onPressed: session.isFirstStep
                ? null
                : () => context.read<CookingModeCubit>().previousStep(),
            icon: const Icon(Icons.arrow_back),
            label: const Text('Previous'),
          ),
          const Spacer(),
          // Step indicator
          Text(
            '${session.currentStepIndex + 1} / ${session.recipe.steps.length}',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          // Next/Complete button
          FilledButton.icon(
            onPressed: () {
              if (session.isLastStep) {
                context.read<CookingModeCubit>().completeSession();
              } else {
                context.read<CookingModeCubit>().nextStep();
              }
            },
            icon: Icon(
              session.isLastStep ? Icons.check : Icons.arrow_forward,
            ),
            label: Text(session.isLastStep ? 'Complete' : 'Next'),
          ),
        ],
      ),
    );
  }
}

class _TimersSheet extends StatelessWidget {
  const _TimersSheet({
    required this.timers,
    required this.scrollController,
    this.onAddTimer,
  });

  final List<CookingTimer> timers;
  final ScrollController scrollController;
  final VoidCallback? onAddTimer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Text(
                'Active Timers',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: onAddTimer,
                icon: const Icon(Icons.add),
                label: const Text('Add Timer'),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: timers.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.timer_off,
                        size: 48,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No active timers',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: timers.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: CookingTimerWidget(timer: timers[index]),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _StepsSheet extends StatelessWidget {
  const _StepsSheet({
    required this.steps,
    required this.currentIndex,
    required this.scrollController,
    required this.onStepTap,
  });

  final List<RecipeStep> steps;
  final int currentIndex;
  final ScrollController scrollController;
  final void Function(int) onStepTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'All Steps',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: ListView.builder(
            controller: scrollController,
            itemCount: steps.length,
            itemBuilder: (context, index) {
              final step = steps[index];
              final isCurrent = index == currentIndex;
              final isCompleted = index < currentIndex;

              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: isCurrent
                      ? colorScheme.primary
                      : isCompleted
                          ? colorScheme.primaryContainer
                          : colorScheme.surfaceContainerHighest,
                  child: isCompleted
                      ? Icon(
                          Icons.check,
                          color: colorScheme.onPrimaryContainer,
                          size: 18,
                        )
                      : Text(
                          '${index + 1}',
                          style: TextStyle(
                            color: isCurrent
                                ? colorScheme.onPrimary
                                : colorScheme.onSurfaceVariant,
                          ),
                        ),
                ),
                title: Text(
                  step.instruction,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: isCurrent ? FontWeight.w600 : null,
                  ),
                ),
                subtitle: step.duration != null
                    ? Text('${(step.duration! / 60).ceil()} min')
                    : null,
                selected: isCurrent,
                onTap: () => onStepTap(index),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _CompletedView extends StatelessWidget {
  const _CompletedView({required this.session});

  final CookingSession session;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.celebration, size: 64, color: Colors.amber),
            const SizedBox(height: 24),
            Text(
              'Cooking Complete!',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(session.recipe.title),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => context.pop(),
              child: const Text('Done'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({
    required this.message,
    this.session,
  });

  final String message;
  final CookingSession? session;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Error')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                'Something went wrong',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => context.pop(),
                child: const Text('Go Back'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
