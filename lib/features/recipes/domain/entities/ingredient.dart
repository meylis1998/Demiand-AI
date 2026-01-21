import 'package:equatable/equatable.dart';

/// Represents an ingredient in a recipe
class Ingredient extends Equatable {
  /// Creates an Ingredient
  const Ingredient({
    required this.id,
    required this.name,
    required this.amount,
    required this.unit,
    this.notes,
    this.isOptional = false,
  });

  /// Unique identifier
  final String id;

  /// Name of the ingredient
  final String name;

  /// Amount needed
  final double amount;

  /// Unit of measurement
  final IngredientUnit unit;

  /// Additional notes (e.g., "diced", "room temperature")
  final String? notes;

  /// Whether this ingredient is optional
  final bool isOptional;

  /// Formatted display string
  String get displayAmount {
    if (amount == amount.roundToDouble()) {
      return '${amount.toInt()} ${unit.abbreviation}';
    }
    return '${amount.toStringAsFixed(1)} ${unit.abbreviation}';
  }

  /// Full display string with name
  String get displayString {
    final buffer = StringBuffer()..write('$displayAmount $name');
    if (notes != null) {
      buffer.write(', $notes');
    }
    if (isOptional) {
      buffer.write(' (optional)');
    }
    return buffer.toString();
  }

  /// Creates a copy with updated fields
  Ingredient copyWith({
    String? id,
    String? name,
    double? amount,
    IngredientUnit? unit,
    String? notes,
    bool? isOptional,
  }) {
    return Ingredient(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      unit: unit ?? this.unit,
      notes: notes ?? this.notes,
      isOptional: isOptional ?? this.isOptional,
    );
  }

  @override
  List<Object?> get props => [id, name, amount, unit, notes, isOptional];
}

/// Units of measurement for ingredients
enum IngredientUnit {
  // Volume
  /// Teaspoons
  teaspoon,

  /// Tablespoons
  tablespoon,

  /// Cups
  cup,

  /// Milliliters
  milliliter,

  /// Liters
  liter,

  /// Fluid ounces
  fluidOunce,

  // Weight
  /// Grams
  gram,

  /// Kilograms
  kilogram,

  /// Ounces
  ounce,

  /// Pounds
  pound,

  // Count
  /// Individual pieces
  piece,

  /// Whole items
  whole,

  /// Pinch (for spices)
  pinch,

  /// Cloves (for garlic)
  clove,

  /// Slices
  slice,

  /// To taste
  toTaste,
}

/// Extension for ingredient unit properties
extension IngredientUnitExtension on IngredientUnit {
  /// Abbreviated form of the unit
  String get abbreviation {
    switch (this) {
      case IngredientUnit.teaspoon:
        return 'tsp';
      case IngredientUnit.tablespoon:
        return 'tbsp';
      case IngredientUnit.cup:
        return 'cup';
      case IngredientUnit.milliliter:
        return 'ml';
      case IngredientUnit.liter:
        return 'L';
      case IngredientUnit.fluidOunce:
        return 'fl oz';
      case IngredientUnit.gram:
        return 'g';
      case IngredientUnit.kilogram:
        return 'kg';
      case IngredientUnit.ounce:
        return 'oz';
      case IngredientUnit.pound:
        return 'lb';
      case IngredientUnit.piece:
        return 'pc';
      case IngredientUnit.whole:
        return '';
      case IngredientUnit.pinch:
        return 'pinch';
      case IngredientUnit.clove:
        return 'clove';
      case IngredientUnit.slice:
        return 'slice';
      case IngredientUnit.toTaste:
        return 'to taste';
    }
  }

  /// Full name of the unit
  String get fullName {
    switch (this) {
      case IngredientUnit.teaspoon:
        return 'teaspoon';
      case IngredientUnit.tablespoon:
        return 'tablespoon';
      case IngredientUnit.cup:
        return 'cup';
      case IngredientUnit.milliliter:
        return 'milliliter';
      case IngredientUnit.liter:
        return 'liter';
      case IngredientUnit.fluidOunce:
        return 'fluid ounce';
      case IngredientUnit.gram:
        return 'gram';
      case IngredientUnit.kilogram:
        return 'kilogram';
      case IngredientUnit.ounce:
        return 'ounce';
      case IngredientUnit.pound:
        return 'pound';
      case IngredientUnit.piece:
        return 'piece';
      case IngredientUnit.whole:
        return 'whole';
      case IngredientUnit.pinch:
        return 'pinch';
      case IngredientUnit.clove:
        return 'clove';
      case IngredientUnit.slice:
        return 'slice';
      case IngredientUnit.toTaste:
        return 'to taste';
    }
  }
}
