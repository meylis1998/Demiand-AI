import 'package:demiand_ai/features/recipes/domain/entities/recipe.dart';
import 'package:demiand_ai/features/recipes/domain/repositories/recipe_repository.dart';
import 'package:flutter/material.dart';

/// Bottom sheet for filtering recipes
class RecipeFilterSheet extends StatefulWidget {
  /// Creates a RecipeFilterSheet
  const RecipeFilterSheet({
    this.currentFilter,
    this.currentSort = RecipeSort.newest,
    required this.onApply,
    super.key,
  });

  /// Current filter
  final RecipeFilter? currentFilter;

  /// Current sort order
  final RecipeSort currentSort;

  /// Called when filter is applied
  final void Function(RecipeFilter? filter, RecipeSort sort) onApply;

  @override
  State<RecipeFilterSheet> createState() => _RecipeFilterSheetState();
}

class _RecipeFilterSheetState extends State<RecipeFilterSheet> {
  late RecipeCategory? _selectedCategory;
  late RecipeDifficulty? _selectedDifficulty;
  late int? _maxTime;
  late RecipeSort _selectedSort;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.currentFilter?.category;
    _selectedDifficulty = widget.currentFilter?.difficulty;
    _maxTime = widget.currentFilter?.maxTotalTime;
    _selectedSort = widget.currentSort;
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.outline,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Filter & Sort',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    TextButton(
                      onPressed: _resetFilters,
                      child: const Text('Reset'),
                    ),
                  ],
                ),
              ),

              const Divider(),

              // Content
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Sort
                    _SectionTitle(title: 'Sort by'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: RecipeSort.values.map((sort) {
                        return ChoiceChip(
                          label: Text(_sortDisplayName(sort)),
                          selected: _selectedSort == sort,
                          onSelected: (selected) {
                            if (selected) {
                              setState(() => _selectedSort = sort);
                            }
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),

                    // Category
                    _SectionTitle(title: 'Category'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: RecipeCategory.values.map((category) {
                        return FilterChip(
                          label: Text(category.displayName),
                          selected: _selectedCategory == category,
                          onSelected: (selected) {
                            setState(() {
                              _selectedCategory = selected ? category : null;
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),

                    // Difficulty
                    _SectionTitle(title: 'Difficulty'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: RecipeDifficulty.values.map((difficulty) {
                        return FilterChip(
                          label: Text(difficulty.displayName),
                          selected: _selectedDifficulty == difficulty,
                          onSelected: (selected) {
                            setState(() {
                              _selectedDifficulty = selected ? difficulty : null;
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),

                    // Max time
                    _SectionTitle(title: 'Maximum time'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [15, 30, 45, 60, 90, 120].map((time) {
                        return FilterChip(
                          label: Text(_formatTime(time)),
                          selected: _maxTime == time,
                          onSelected: (selected) {
                            setState(() {
                              _maxTime = selected ? time : null;
                            });
                          },
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),

              // Apply button
              Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _applyFilters,
                    child: const Text('Apply Filters'),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _sortDisplayName(RecipeSort sort) {
    return switch (sort) {
      RecipeSort.newest => 'Newest',
      RecipeSort.oldest => 'Oldest',
      RecipeSort.rating => 'Highest Rated',
      RecipeSort.popularity => 'Most Popular',
      RecipeSort.quickest => 'Quickest',
      RecipeSort.alphabetical => 'A-Z',
    };
  }

  String _formatTime(int minutes) {
    if (minutes < 60) {
      return '$minutes min';
    }
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    if (mins == 0) {
      return '$hours hr';
    }
    return '$hours hr $mins min';
  }

  void _resetFilters() {
    setState(() {
      _selectedCategory = null;
      _selectedDifficulty = null;
      _maxTime = null;
      _selectedSort = RecipeSort.newest;
    });
  }

  void _applyFilters() {
    final hasFilters = _selectedCategory != null ||
        _selectedDifficulty != null ||
        _maxTime != null;

    final filter = hasFilters
        ? RecipeFilter(
            category: _selectedCategory,
            difficulty: _selectedDifficulty,
            maxTotalTime: _maxTime,
          )
        : null;

    widget.onApply(filter, _selectedSort);
    Navigator.of(context).pop();
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
    );
  }
}
