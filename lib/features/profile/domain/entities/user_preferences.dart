import 'package:equatable/equatable.dart';

/// User preferences for the application
class UserPreferences extends Equatable {
  /// Creates UserPreferences
  const UserPreferences({
    this.isDarkMode = false,
    this.notificationsEnabled = true,
    this.emailNotifications = true,
    this.pushNotifications = true,
    this.language = 'en',
    this.measurementUnit = MeasurementUnit.metric,
    this.temperatureUnit = TemperatureUnit.celsius,
    this.defaultServings = 4,
    this.dietaryRestrictions = const [],
    this.allergens = const [],
  });

  /// Creates default preferences
  const UserPreferences.defaults() : this();

  /// Whether dark mode is enabled
  final bool isDarkMode;

  /// Whether notifications are enabled globally
  final bool notificationsEnabled;

  /// Whether email notifications are enabled
  final bool emailNotifications;

  /// Whether push notifications are enabled
  final bool pushNotifications;

  /// Preferred language code
  final String language;

  /// Preferred measurement unit
  final MeasurementUnit measurementUnit;

  /// Preferred temperature unit
  final TemperatureUnit temperatureUnit;

  /// Default number of servings for recipes
  final int defaultServings;

  /// User's dietary restrictions
  final List<DietaryRestriction> dietaryRestrictions;

  /// User's allergens
  final List<Allergen> allergens;

  /// Creates a copy with updated fields
  UserPreferences copyWith({
    bool? isDarkMode,
    bool? notificationsEnabled,
    bool? emailNotifications,
    bool? pushNotifications,
    String? language,
    MeasurementUnit? measurementUnit,
    TemperatureUnit? temperatureUnit,
    int? defaultServings,
    List<DietaryRestriction>? dietaryRestrictions,
    List<Allergen>? allergens,
  }) {
    return UserPreferences(
      isDarkMode: isDarkMode ?? this.isDarkMode,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      emailNotifications: emailNotifications ?? this.emailNotifications,
      pushNotifications: pushNotifications ?? this.pushNotifications,
      language: language ?? this.language,
      measurementUnit: measurementUnit ?? this.measurementUnit,
      temperatureUnit: temperatureUnit ?? this.temperatureUnit,
      defaultServings: defaultServings ?? this.defaultServings,
      dietaryRestrictions: dietaryRestrictions ?? this.dietaryRestrictions,
      allergens: allergens ?? this.allergens,
    );
  }

  @override
  List<Object?> get props => [
        isDarkMode,
        notificationsEnabled,
        emailNotifications,
        pushNotifications,
        language,
        measurementUnit,
        temperatureUnit,
        defaultServings,
        dietaryRestrictions,
        allergens,
      ];
}

/// Measurement unit preference
enum MeasurementUnit {
  /// Metric system (grams, ml, km)
  metric,

  /// Imperial system (oz, cups, miles)
  imperial,
}

/// Temperature unit preference
enum TemperatureUnit {
  /// Celsius
  celsius,

  /// Fahrenheit
  fahrenheit,
}

/// Dietary restriction types
enum DietaryRestriction {
  /// Vegetarian - no meat
  vegetarian,

  /// Vegan - no animal products
  vegan,

  /// Gluten-free diet
  glutenFree,

  /// Dairy-free diet
  dairyFree,

  /// Keto diet
  keto,

  /// Paleo diet
  paleo,

  /// Halal food
  halal,

  /// Kosher food
  kosher,

  /// Low sodium diet
  lowSodium,

  /// Low sugar diet
  lowSugar,
}

/// Common food allergens
enum Allergen {
  /// Peanuts
  peanuts,

  /// Tree nuts
  treeNuts,

  /// Milk/dairy
  dairy,

  /// Eggs
  eggs,

  /// Wheat/gluten
  wheat,

  /// Soy
  soy,

  /// Fish
  fish,

  /// Shellfish
  shellfish,

  /// Sesame
  sesame,
}
