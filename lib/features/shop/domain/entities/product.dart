import 'package:equatable/equatable.dart';

/// Represents a product in the shop
class Product extends Equatable {
  /// Creates a Product
  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    this.description,
    this.images = const [],
    this.rating = 0,
    this.reviewsCount = 0,
    this.originalPrice,
    this.discountPercentage,
    this.inStock = true,
    this.stockQuantity,
    this.specifications = const {},
    this.tags = const [],
    this.relatedRecipeIds = const [],
    this.brand,
    this.sku,
  });

  /// Unique product identifier
  final String id;

  /// Product name
  final String name;

  /// Product description
  final String? description;

  /// Current price
  final double price;

  /// Original price (before discount)
  final double? originalPrice;

  /// Discount percentage if on sale
  final int? discountPercentage;

  /// Product category
  final ProductCategory category;

  /// Product images URLs
  final List<String> images;

  /// Average rating (0-5)
  final double rating;

  /// Number of reviews
  final int reviewsCount;

  /// Whether the product is in stock
  final bool inStock;

  /// Available stock quantity
  final int? stockQuantity;

  /// Technical specifications
  final Map<String, String> specifications;

  /// Product tags
  final List<String> tags;

  /// Related recipe IDs
  final List<String> relatedRecipeIds;

  /// Brand name
  final String? brand;

  /// Stock keeping unit
  final String? sku;

  /// Whether the product is on sale
  bool get isOnSale => discountPercentage != null && discountPercentage! > 0;

  /// Main image URL
  String? get mainImage => images.isNotEmpty ? images.first : null;

  /// Creates a copy with updated fields
  Product copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    double? originalPrice,
    int? discountPercentage,
    ProductCategory? category,
    List<String>? images,
    double? rating,
    int? reviewsCount,
    bool? inStock,
    int? stockQuantity,
    Map<String, String>? specifications,
    List<String>? tags,
    List<String>? relatedRecipeIds,
    String? brand,
    String? sku,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      originalPrice: originalPrice ?? this.originalPrice,
      discountPercentage: discountPercentage ?? this.discountPercentage,
      category: category ?? this.category,
      images: images ?? this.images,
      rating: rating ?? this.rating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      inStock: inStock ?? this.inStock,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      specifications: specifications ?? this.specifications,
      tags: tags ?? this.tags,
      relatedRecipeIds: relatedRecipeIds ?? this.relatedRecipeIds,
      brand: brand ?? this.brand,
      sku: sku ?? this.sku,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        price,
        originalPrice,
        discountPercentage,
        category,
        images,
        rating,
        reviewsCount,
        inStock,
        stockQuantity,
        specifications,
        tags,
        relatedRecipeIds,
        brand,
        sku,
      ];
}

/// Product categories
enum ProductCategory {
  /// Kitchen appliances
  appliances,

  /// Cookware
  cookware,

  /// Utensils and tools
  utensils,

  /// Food and ingredients
  ingredients,

  /// Kitchen accessories
  accessories,

  /// Smart home devices
  smartDevices,

  /// Storage solutions
  storage,

  /// Other products
  other,
}

/// Extension for ProductCategory
extension ProductCategoryX on ProductCategory {
  /// Display name for the category
  String get displayName {
    switch (this) {
      case ProductCategory.appliances:
        return 'Appliances';
      case ProductCategory.cookware:
        return 'Cookware';
      case ProductCategory.utensils:
        return 'Utensils & Tools';
      case ProductCategory.ingredients:
        return 'Ingredients';
      case ProductCategory.accessories:
        return 'Accessories';
      case ProductCategory.smartDevices:
        return 'Smart Devices';
      case ProductCategory.storage:
        return 'Storage';
      case ProductCategory.other:
        return 'Other';
    }
  }
}
