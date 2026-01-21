import 'package:demiand_ai/features/profile/domain/entities/user_preferences.dart';

/// Data model for user preferences
class UserPreferencesModel extends UserPreferences {
  /// Creates a UserPreferencesModel
  const UserPreferencesModel({
    super.isDarkMode,
    super.notificationsEnabled,
    super.emailNotifications,
    super.pushNotifications,
    super.language,
    super.measurementUnit,
    super.temperatureUnit,
    super.defaultServings,
    super.dietaryRestrictions,
    super.allergens,
  });

  /// Creates a UserPreferencesModel from JSON
  factory UserPreferencesModel.fromJson(Map<String, dynamic> json) {
    return UserPreferencesModel(
      isDarkMode: json['is_dark_mode'] as bool? ?? false,
      notificationsEnabled: json['notifications_enabled'] as bool? ?? true,
      emailNotifications: json['email_notifications'] as bool? ?? true,
      pushNotifications: json['push_notifications'] as bool? ?? true,
      language: json['language'] as String? ?? 'en',
      measurementUnit: _parseMeasurementUnit(json['measurement_unit']),
      temperatureUnit: _parseTemperatureUnit(json['temperature_unit']),
      defaultServings: json['default_servings'] as int? ?? 4,
      dietaryRestrictions: _parseDietaryRestrictions(
        json['dietary_restrictions'] as List<dynamic>?,
      ),
      allergens: _parseAllergens(json['allergens'] as List<dynamic>?),
    );
  }

  /// Creates a UserPreferencesModel from domain entity
  factory UserPreferencesModel.fromEntity(UserPreferences preferences) {
    return UserPreferencesModel(
      isDarkMode: preferences.isDarkMode,
      notificationsEnabled: preferences.notificationsEnabled,
      emailNotifications: preferences.emailNotifications,
      pushNotifications: preferences.pushNotifications,
      language: preferences.language,
      measurementUnit: preferences.measurementUnit,
      temperatureUnit: preferences.temperatureUnit,
      defaultServings: preferences.defaultServings,
      dietaryRestrictions: preferences.dietaryRestrictions,
      allergens: preferences.allergens,
    );
  }

  /// Converts to JSON
  Map<String, dynamic> toJson() {
    return {
      'is_dark_mode': isDarkMode,
      'notifications_enabled': notificationsEnabled,
      'email_notifications': emailNotifications,
      'push_notifications': pushNotifications,
      'language': language,
      'measurement_unit': measurementUnit.name,
      'temperature_unit': temperatureUnit.name,
      'default_servings': defaultServings,
      'dietary_restrictions':
          dietaryRestrictions.map((e) => e.name).toList(),
      'allergens': allergens.map((e) => e.name).toList(),
    };
  }

  static MeasurementUnit _parseMeasurementUnit(dynamic value) {
    if (value == null) return MeasurementUnit.metric;
    return MeasurementUnit.values.firstWhere(
      (e) => e.name == value,
      orElse: () => MeasurementUnit.metric,
    );
  }

  static TemperatureUnit _parseTemperatureUnit(dynamic value) {
    if (value == null) return TemperatureUnit.celsius;
    return TemperatureUnit.values.firstWhere(
      (e) => e.name == value,
      orElse: () => TemperatureUnit.celsius,
    );
  }

  static List<DietaryRestriction> _parseDietaryRestrictions(
    List<dynamic>? values,
  ) {
    if (values == null) return [];
    return values
        .map(
          (e) => DietaryRestriction.values.firstWhere(
            (r) => r.name == e,
            orElse: () => DietaryRestriction.vegetarian,
          ),
        )
        .toList();
  }

  static List<Allergen> _parseAllergens(List<dynamic>? values) {
    if (values == null) return [];
    return values
        .map(
          (e) => Allergen.values.firstWhere(
            (a) => a.name == e,
            orElse: () => Allergen.peanuts,
          ),
        )
        .toList();
  }
}
