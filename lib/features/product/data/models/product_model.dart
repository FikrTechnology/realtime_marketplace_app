import '../../domain/entities/product_entity.dart';

/// Product model for data layer
/// Handles JSON serialization/deserialization
/// Extends Product entity for domain compatibility
class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.name,
    required super.description,
    required super.price,
    required super.imageUrl,
    required super.category,
    required super.isAvailable,
    required super.stock,
    required super.createdAt,
  });

  /// Create ProductModel from JSON
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      price: (json['price'] as num).toDouble(),
      imageUrl: json['image_url'] as String,
      category: json['category'] as String,
      isAvailable: json['is_available'] as bool,
      stock: json['stock'] as int,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  /// Convert ProductModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'image_url': imageUrl,
      'category': category,
      'is_available': isAvailable,
      'stock': stock,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Create ProductModel from Product entity
  factory ProductModel.fromEntity(Product product) {
    return ProductModel(
      id: product.id,
      name: product.name,
      description: product.description,
      price: product.price,
      imageUrl: product.imageUrl,
      category: product.category,
      isAvailable: product.isAvailable,
      stock: product.stock,
      createdAt: product.createdAt,
    );
  }

  /// Convert to Product entity
  Product toEntity() {
    return Product(
      id: id,
      name: name,
      description: description,
      price: price,
      imageUrl: imageUrl,
      category: category,
      isAvailable: isAvailable,
      stock: stock,
      createdAt: createdAt,
    );
  }
}
