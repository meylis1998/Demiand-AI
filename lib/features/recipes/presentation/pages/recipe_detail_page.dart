import 'package:demiand_ai/core/di/injection.dart';
import 'package:demiand_ai/features/recipes/domain/entities/ingredient.dart';
import 'package:demiand_ai/features/recipes/domain/entities/recipe.dart';
import 'package:demiand_ai/features/recipes/presentation/cubit/recipe_detail_cubit.dart';
import 'package:demiand_ai/features/recipes/presentation/cubit/recipe_detail_state.dart';
import 'package:demiand_ai/shared/presentation/widgets/app_error_widget.dart';
import 'package:demiand_ai/shared/presentation/widgets/loading_indicator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Page displaying recipe details
class RecipeDetailPage extends StatelessWidget {
  /// Creates a RecipeDetailPage
  const RecipeDetailPage({
    required this.recipeId,
    super.key,
  });

  /// Recipe ID to display
  final String recipeId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<RecipeDetailCubit>()..loadRecipe(recipeId),
      child: const _RecipeDetailView(),
    );
  }
}

class _RecipeDetailView extends StatelessWidget {
  const _RecipeDetailView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RecipeDetailCubit, RecipeDetailState>(
      builder: (context, state) {
        return Scaffold(
          body: switch (state.status) {
            RecipeDetailStatus.initial ||
            RecipeDetailStatus.loading =>
              const LoadingIndicator(),
            RecipeDetailStatus.error => AppErrorWidget(
                message: state.errorMessage ?? 'Failed to load recipe',
                onRetry: () {
                  final cubit = context.read<RecipeDetailCubit>();
                  if (state.recipe != null) {
                    cubit.loadRecipe(state.recipe!.id);
                  }
                },
              ),
            _ => _buildContent(context, state),
          },
          floatingActionButton: state.recipe != null
              ? FloatingActionButton.extended(
                  onPressed: () => _startCookingMode(context),
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Start Cooking'),
                )
              : null,
        );
      },
    );
  }

  Widget _buildContent(BuildContext context, RecipeDetailState state) {
    final recipe = state.recipe!;

    return CustomScrollView(
      slivers: [
        // Hero image
        SliverAppBar(
          expandedHeight: 300,
          pinned: true,
          flexibleSpace: FlexibleSpaceBar(
            title: Text(
              recipe.title,
              style: const TextStyle(
                shadows: [
                  Shadow(
                    blurRadius: 4,
                  ),
                ],
              ),
            ),
            background: recipe.imageUrl != null
                ? Image.network(
                    recipe.imageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const _PlaceholderImage(),
                  )
                : const _PlaceholderImage(),
          ),
          actions: [
            IconButton(
              icon: Icon(
                state.recipe!.isFavorite
                    ? Icons.favorite
                    : Icons.favorite_border,
                color: state.recipe!.isFavorite ? Colors.red : null,
              ),
              onPressed: () =>
                  context.read<RecipeDetailCubit>().toggleFavorite(),
            ),
            IconButton(
              icon: Icon(
                state.isCached
                    ? Icons.offline_pin
                    : Icons.download_for_offline_outlined,
              ),
              onPressed: () {
                if (state.isCached) {
                  context.read<RecipeDetailCubit>().uncacheRecipe();
                } else {
                  context.read<RecipeDetailCubit>().cacheRecipe();
                }
              },
            ),
            IconButton(
              icon: const Icon(Icons.share),
              onPressed: () {
                // TODO: Implement share
              },
            ),
          ],
        ),

        // Recipe info
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Quick stats
                _QuickStatsRow(recipe: recipe),
                const SizedBox(height: 16),

                // Description
                Text(
                  recipe.description,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 24),

                // Author info
                if (recipe.authorName != null) ...[
                  _AuthorInfo(recipe: recipe),
                  const SizedBox(height: 24),
                ],

                // Nutrition info
                if (recipe.nutritionInfo != null) ...[
                  _NutritionSection(nutritionInfo: recipe.nutritionInfo!),
                  const SizedBox(height: 24),
                ],

                // Ingredients
                _SectionTitle(title: 'Ingredients'),
                const SizedBox(height: 12),
                ...recipe.ingredients.map(
                  (ingredient) => _IngredientItem(ingredient: ingredient),
                ),
                const SizedBox(height: 24),

                // Steps
                _SectionTitle(title: 'Instructions'),
                const SizedBox(height: 12),
                ...recipe.steps.map(
                  (step) => _StepItem(step: step),
                ),
                const SizedBox(height: 80), // Space for FAB
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _startCookingMode(BuildContext context) {
    context.read<RecipeDetailCubit>().startCookingMode();
    _showCookingModeSheet(context);
  }

  void _showCookingModeSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      builder: (sheetContext) => BlocProvider.value(
        value: context.read<RecipeDetailCubit>(),
        child: const _CookingModeSheet(),
      ),
    );
  }
}

class _PlaceholderImage extends StatelessWidget {
  const _PlaceholderImage();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const Center(
        child: Icon(Icons.restaurant, size: 64),
      ),
    );
  }
}

class _QuickStatsRow extends StatelessWidget {
  const _QuickStatsRow({required this.recipe});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _StatItem(
          icon: Icons.schedule,
          label: 'Total Time',
          value: recipe.formattedTotalTime,
        ),
        _StatItem(
          icon: Icons.restaurant,
          label: 'Servings',
          value: '${recipe.servings}',
        ),
        _StatItem(
          icon: Icons.signal_cellular_alt,
          label: 'Difficulty',
          value: recipe.difficulty.displayName,
        ),
        if (recipe.rating > 0)
          _StatItem(
            icon: Icons.star,
            label: 'Rating',
            value: recipe.rating.toStringAsFixed(1),
          ),
      ],
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _AuthorInfo extends StatelessWidget {
  const _AuthorInfo({required this.recipe});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          backgroundImage: recipe.authorAvatarUrl != null
              ? NetworkImage(recipe.authorAvatarUrl!)
              : null,
          child: recipe.authorAvatarUrl == null
              ? const Icon(Icons.person)
              : null,
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'By ${recipe.authorName}',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            if (recipe.createdAt != null)
              Text(
                'Posted on ${_formatDate(recipe.createdAt!)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

class _NutritionSection extends StatelessWidget {
  const _NutritionSection({required this.nutritionInfo});

  final NutritionInfo nutritionInfo;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Nutrition per serving',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                _NutritionItem(
                  label: 'Calories',
                  value: '${nutritionInfo.calories}',
                ),
                if (nutritionInfo.protein != null)
                  _NutritionItem(
                    label: 'Protein',
                    value: '${nutritionInfo.protein!.toStringAsFixed(1)}g',
                  ),
                if (nutritionInfo.carbohydrates != null)
                  _NutritionItem(
                    label: 'Carbs',
                    value: '${nutritionInfo.carbohydrates!.toStringAsFixed(1)}g',
                  ),
                if (nutritionInfo.fat != null)
                  _NutritionItem(
                    label: 'Fat',
                    value: '${nutritionInfo.fat!.toStringAsFixed(1)}g',
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _NutritionItem extends StatelessWidget {
  const _NutritionItem({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
    );
  }
}

class _IngredientItem extends StatelessWidget {
  const _IngredientItem({required this.ingredient});

  final Ingredient ingredient;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.circle, size: 8),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              ingredient.displayString,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );
  }
}

class _StepItem extends StatelessWidget {
  const _StepItem({required this.step});

  final RecipeStep step;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            child: Text('${step.stepNumber}'),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step.instruction,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                if (step.duration != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.timer, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        '${step.duration} min',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CookingModeSheet extends StatelessWidget {
  const _CookingModeSheet();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RecipeDetailCubit, RecipeDetailState>(
      builder: (context, state) {
        final currentStep = state.currentStep;
        if (currentStep == null) {
          return const SizedBox.shrink();
        }

        return Container(
          height: MediaQuery.of(context).size.height * 0.8,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Cooking Mode',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),

              // Progress indicator
              LinearProgressIndicator(
                value: state.cookingProgress,
              ),

              // Step content
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Step ${currentStep.stepNumber}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 24),
                      Text(
                        currentStep.instruction,
                        style: Theme.of(context).textTheme.headlineSmall,
                        textAlign: TextAlign.center,
                      ),
                      if (currentStep.duration != null) ...[
                        const SizedBox(height: 24),
                        Chip(
                          avatar: const Icon(Icons.timer),
                          label: Text('${currentStep.duration} min'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              // Navigation
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: state.hasPreviousStep
                            ? () =>
                                context.read<RecipeDetailCubit>().previousStep()
                            : null,
                        child: const Text('Previous'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: FilledButton(
                        onPressed: state.hasNextStep
                            ? () =>
                                context.read<RecipeDetailCubit>().nextStep()
                            : () => Navigator.of(context).pop(),
                        child: Text(state.hasNextStep ? 'Next' : 'Done'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
