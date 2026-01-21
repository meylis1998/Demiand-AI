import 'package:demiand_ai/core/di/injection.dart';
import 'package:demiand_ai/core/extensions/context_extensions.dart';
import 'package:demiand_ai/features/profile/domain/entities/user_preferences.dart';
import 'package:demiand_ai/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:demiand_ai/features/profile/presentation/cubit/profile_state.dart';
import 'package:demiand_ai/shared/presentation/widgets/loading_indicator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Settings page for user preferences
class SettingsPage extends StatelessWidget {
  /// Creates a SettingsPage
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ProfileCubit>()..loadPreferences(),
      child: const _SettingsView(),
    );
  }
}

class _SettingsView extends StatelessWidget {
  const _SettingsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: BlocConsumer<ProfileCubit, ProfileState>(
        listener: (context, state) {
          if (state.hasError) {
            context.showErrorSnackBar(state.errorMessage!);
          }
          if (state.status == ProfileStatus.updateSuccess) {
            context.showSuccessSnackBar('Settings updated');
          }
        },
        builder: (context, state) {
          if (state.status == ProfileStatus.loading &&
              state.preferences == null) {
            return const Center(child: LoadingIndicator());
          }

          final prefs = state.preferences ?? const UserPreferences.defaults();

          return ListView(
            children: [
              _buildSection(
                context,
                title: 'Appearance',
                children: [
                  SwitchListTile(
                    secondary: const Icon(Icons.dark_mode_outlined),
                    title: const Text('Dark Mode'),
                    subtitle: const Text('Use dark theme'),
                    value: prefs.isDarkMode,
                    onChanged: state.isLoading
                        ? null
                        : (_) => context.read<ProfileCubit>().toggleDarkMode(),
                  ),
                ],
              ),
              _buildSection(
                context,
                title: 'Notifications',
                children: [
                  SwitchListTile(
                    secondary: const Icon(Icons.notifications_outlined),
                    title: const Text('Push Notifications'),
                    subtitle: const Text('Receive push notifications'),
                    value: prefs.pushNotifications,
                    onChanged: state.isLoading
                        ? null
                        : (_) =>
                            context.read<ProfileCubit>().toggleNotifications(),
                  ),
                  SwitchListTile(
                    secondary: const Icon(Icons.email_outlined),
                    title: const Text('Email Notifications'),
                    subtitle: const Text('Receive email updates'),
                    value: prefs.emailNotifications,
                    onChanged: state.isLoading
                        ? null
                        : (value) {
                            context.read<ProfileCubit>().updatePreferences(
                                  prefs.copyWith(emailNotifications: value),
                                );
                          },
                  ),
                ],
              ),
              _buildSection(
                context,
                title: 'Cooking Preferences',
                children: [
                  ListTile(
                    leading: const Icon(Icons.straighten),
                    title: const Text('Measurement Unit'),
                    subtitle: Text(_measurementUnitLabel(prefs.measurementUnit)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showMeasurementUnitPicker(context, prefs),
                  ),
                  ListTile(
                    leading: const Icon(Icons.thermostat),
                    title: const Text('Temperature Unit'),
                    subtitle: Text(_temperatureUnitLabel(prefs.temperatureUnit)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showTemperatureUnitPicker(context, prefs),
                  ),
                  ListTile(
                    leading: const Icon(Icons.people),
                    title: const Text('Default Servings'),
                    subtitle: Text('${prefs.defaultServings} servings'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showServingsPicker(context, prefs),
                  ),
                ],
              ),
              _buildSection(
                context,
                title: 'Dietary',
                children: [
                  ListTile(
                    leading: const Icon(Icons.restaurant_menu),
                    title: const Text('Dietary Restrictions'),
                    subtitle: Text(
                      prefs.dietaryRestrictions.isEmpty
                          ? 'None'
                          : prefs.dietaryRestrictions
                              .map((e) => _dietaryLabel(e))
                              .join(', '),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showDietaryRestrictionsDialog(context, prefs),
                  ),
                  ListTile(
                    leading: const Icon(Icons.warning_amber_outlined),
                    title: const Text('Allergens'),
                    subtitle: Text(
                      prefs.allergens.isEmpty
                          ? 'None'
                          : prefs.allergens
                              .map((e) => _allergenLabel(e))
                              .join(', '),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showAllergensDialog(context, prefs),
                  ),
                ],
              ),
              _buildSection(
                context,
                title: 'Language',
                children: [
                  ListTile(
                    leading: const Icon(Icons.language),
                    title: const Text('Language'),
                    subtitle: Text(_languageLabel(prefs.language)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showLanguagePicker(context, prefs),
                  ),
                ],
              ),
              const SizedBox(height: 32),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
          child: Text(
            title,
            style: context.textTheme.titleSmall?.copyWith(
              color: context.theme.colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        ...children,
        const Divider(),
      ],
    );
  }

  String _measurementUnitLabel(MeasurementUnit unit) {
    switch (unit) {
      case MeasurementUnit.metric:
        return 'Metric (g, ml, km)';
      case MeasurementUnit.imperial:
        return 'Imperial (oz, cups, miles)';
    }
  }

  String _temperatureUnitLabel(TemperatureUnit unit) {
    switch (unit) {
      case TemperatureUnit.celsius:
        return 'Celsius';
      case TemperatureUnit.fahrenheit:
        return 'Fahrenheit';
    }
  }

  String _dietaryLabel(DietaryRestriction restriction) {
    switch (restriction) {
      case DietaryRestriction.vegetarian:
        return 'Vegetarian';
      case DietaryRestriction.vegan:
        return 'Vegan';
      case DietaryRestriction.glutenFree:
        return 'Gluten-Free';
      case DietaryRestriction.dairyFree:
        return 'Dairy-Free';
      case DietaryRestriction.keto:
        return 'Keto';
      case DietaryRestriction.paleo:
        return 'Paleo';
      case DietaryRestriction.halal:
        return 'Halal';
      case DietaryRestriction.kosher:
        return 'Kosher';
      case DietaryRestriction.lowSodium:
        return 'Low Sodium';
      case DietaryRestriction.lowSugar:
        return 'Low Sugar';
    }
  }

  String _allergenLabel(Allergen allergen) {
    switch (allergen) {
      case Allergen.peanuts:
        return 'Peanuts';
      case Allergen.treeNuts:
        return 'Tree Nuts';
      case Allergen.dairy:
        return 'Dairy';
      case Allergen.eggs:
        return 'Eggs';
      case Allergen.wheat:
        return 'Wheat';
      case Allergen.soy:
        return 'Soy';
      case Allergen.fish:
        return 'Fish';
      case Allergen.shellfish:
        return 'Shellfish';
      case Allergen.sesame:
        return 'Sesame';
    }
  }

  String _languageLabel(String code) {
    switch (code) {
      case 'en':
        return 'English';
      case 'es':
        return 'Spanish';
      case 'fr':
        return 'French';
      case 'de':
        return 'German';
      case 'it':
        return 'Italian';
      case 'pt':
        return 'Portuguese';
      case 'zh':
        return 'Chinese';
      case 'ja':
        return 'Japanese';
      case 'ko':
        return 'Korean';
      default:
        return 'English';
    }
  }

  void _showMeasurementUnitPicker(
    BuildContext context,
    UserPreferences prefs,
  ) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Measurement Unit'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: MeasurementUnit.values.map((unit) {
            return RadioListTile<MeasurementUnit>(
              title: Text(_measurementUnitLabel(unit)),
              value: unit,
              groupValue: prefs.measurementUnit,
              onChanged: (value) {
                if (value != null) {
                  context.read<ProfileCubit>().updatePreferences(
                        prefs.copyWith(measurementUnit: value),
                      );
                  Navigator.of(dialogContext).pop();
                }
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showTemperatureUnitPicker(
    BuildContext context,
    UserPreferences prefs,
  ) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Temperature Unit'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: TemperatureUnit.values.map((unit) {
            return RadioListTile<TemperatureUnit>(
              title: Text(_temperatureUnitLabel(unit)),
              value: unit,
              groupValue: prefs.temperatureUnit,
              onChanged: (value) {
                if (value != null) {
                  context.read<ProfileCubit>().updatePreferences(
                        prefs.copyWith(temperatureUnit: value),
                      );
                  Navigator.of(dialogContext).pop();
                }
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showServingsPicker(BuildContext context, UserPreferences prefs) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Default Servings'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [1, 2, 4, 6, 8, 10, 12].map((servings) {
            return RadioListTile<int>(
              title: Text('$servings servings'),
              value: servings,
              groupValue: prefs.defaultServings,
              onChanged: (value) {
                if (value != null) {
                  context.read<ProfileCubit>().updatePreferences(
                        prefs.copyWith(defaultServings: value),
                      );
                  Navigator.of(dialogContext).pop();
                }
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showDietaryRestrictionsDialog(
    BuildContext context,
    UserPreferences prefs,
  ) {
    final selectedRestrictions = List<DietaryRestriction>.from(
      prefs.dietaryRestrictions,
    );

    showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Dietary Restrictions'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: DietaryRestriction.values.map((restriction) {
                return CheckboxListTile(
                  title: Text(_dietaryLabel(restriction)),
                  value: selectedRestrictions.contains(restriction),
                  onChanged: (value) {
                    setState(() {
                      if (value == true) {
                        selectedRestrictions.add(restriction);
                      } else {
                        selectedRestrictions.remove(restriction);
                      }
                    });
                  },
                );
              }).toList(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                context.read<ProfileCubit>().updatePreferences(
                      prefs.copyWith(dietaryRestrictions: selectedRestrictions),
                    );
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAllergensDialog(BuildContext context, UserPreferences prefs) {
    final selectedAllergens = List<Allergen>.from(prefs.allergens);

    showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Allergens'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: Allergen.values.map((allergen) {
                return CheckboxListTile(
                  title: Text(_allergenLabel(allergen)),
                  value: selectedAllergens.contains(allergen),
                  onChanged: (value) {
                    setState(() {
                      if (value == true) {
                        selectedAllergens.add(allergen);
                      } else {
                        selectedAllergens.remove(allergen);
                      }
                    });
                  },
                );
              }).toList(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                context.read<ProfileCubit>().updatePreferences(
                      prefs.copyWith(allergens: selectedAllergens),
                    );
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _showLanguagePicker(BuildContext context, UserPreferences prefs) {
    final languages = {
      'en': 'English',
      'es': 'Spanish',
      'fr': 'French',
      'de': 'German',
      'it': 'Italian',
      'pt': 'Portuguese',
    };

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Language'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: languages.entries.map((entry) {
            return RadioListTile<String>(
              title: Text(entry.value),
              value: entry.key,
              groupValue: prefs.language,
              onChanged: (value) {
                if (value != null) {
                  context.read<ProfileCubit>().updatePreferences(
                        prefs.copyWith(language: value),
                      );
                  Navigator.of(dialogContext).pop();
                }
              },
            );
          }).toList(),
        ),
      ),
    );
  }
}
