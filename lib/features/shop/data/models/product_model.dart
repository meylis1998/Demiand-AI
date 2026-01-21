import 'package:demiand_ai/features/shop/domain/entities/product.dart';

/// Data model for Product
class ProductModel extends Product {
  /// Creates a ProductModel
  const ProductModel({
    required super.id,
    required super.name,
    required super.price,
    required super.category,
    super.description,
    super.images = const [],
    super.rating = 0,
    super.reviewsCount = 0,
    super.originalPrice,
    super.discountPercentage,
    super.inStock = true,
    super.stockQuantity,
    super.specifications = const {},
    super.tags = const [],
    super.relatedRecipeIds = const [],
    super.brand,
    super.sku,
  });

  /// Creates a ProductModel from JSON
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      price: (json['price'] as num).toDouble(),
      originalPrice: (json['original_price'] as num?)?.toDouble(),
      discountPercentage: json['discount_percentage'] as int?,
      category: ProductCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => ProductCategory.other,
      ),
      images: (json['images'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      reviewsCount: (json['reviews_count'] as num?)?.toInt() ?? 0,
      inStock: (json['in_stock'] as bool?) ?? true,
      stockQuantity: json['stock_quantity'] as int?,
      specifications:
          (json['specifications'] as Map<String, dynamic>?)?.map(
                (k, v) => MapEntry(k, v.toString()),
              ) ??
              const {},
      tags: (json['tags'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      relatedRecipeIds: (json['related_recipe_ids'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      brand: json['brand'] as String?,
      sku: json['sku'] as String?,
    );
  }

  /// Creates a ProductModel from domain entity
  factory ProductModel.fromEntity(Product product) {
    return ProductModel(
      id: product.id,
      name: product.name,
      description: product.description,
      price: product.price,
      originalPrice: product.originalPrice,
      discountPercentage: product.discountPercentage,
      category: product.category,
      images: product.images,
      rating: product.rating,
      reviewsCount: product.reviewsCount,
      inStock: product.inStock,
      stockQuantity: product.stockQuantity,
      specifications: product.specifications,
      tags: product.tags,
      relatedRecipeIds: product.relatedRecipeIds,
      brand: product.brand,
      sku: product.sku,
    );
  }

  /// Converts to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'original_price': originalPrice,
      'discount_percentage': discountPercentage,
      'category': category.name,
      'images': images,
      'rating': rating,
      'reviews_count': reviewsCount,
      'in_stock': inStock,
      'stock_quantity': stockQuantity,
      'specifications': specifications,
      'tags': tags,
      'related_recipe_ids': relatedRecipeIds,
      'brand': brand,
      'sku': sku,
    };
  }
}
