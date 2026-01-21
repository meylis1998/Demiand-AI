import 'package:demiand_ai/features/recipes/domain/entities/ingredient.dart';

/// Data model for Ingredient with JSON serialization
class IngredientModel extends Ingredient {
  /// Creates an IngredientModel
  const IngredientModel({
    required super.id,
    required super.name,
    required super.amount,
    required super.unit,
    super.notes,
    super.isOptional,
  });

  /// Creates an IngredientModel from JSON
  factory IngredientModel.fromJson(Map<String, dynamic> json) {
    return IngredientModel(
      id: json['id'] as String,
      name: json['name'] as String,
      amount: (json['amount'] as num).toDouble(),
      unit: _parseUnit(json['unit'] as String),
      notes: json['notes'] as String?,
      isOptional: json['is_optional'] as bool? ?? false,
    );
  }

  /// Creates an IngredientModel from entity
  factory IngredientModel.fromEntity(Ingredient entity) {
    return IngredientModel(
      id: entity.id,
      name: entity.name,
      amount: entity.amount,
      unit: entity.unit,
      notes: entity.notes,
      isOptional: entity.isOptional,
    );
  }

  /// Converts to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'amount': amount,
      'unit': unit.name,
      'notes': notes,
      'is_optional': isOptional,
    };
  }

  static IngredientUnit _parseUnit(String value) {
    return IngredientUnit.values.firstWhere(
      (e) => e.name == value,
      orElse: () => IngredientUnit.piece,
    );
  }
}
