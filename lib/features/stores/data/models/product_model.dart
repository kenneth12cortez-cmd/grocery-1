class ProductCategory {
  final int id;
  final String name;

  const ProductCategory({required this.id, required this.name});

  factory ProductCategory.fromMap(Map<String, dynamic> map) {
    return ProductCategory(
      id: (map['category_id'] as num).toInt(),
      name: map['category_name'] as String,
    );
  }
}

class Product {
  final int id;
  final String name;
  final String? brand;
  final int? categoryId;
  final int? storeId;
  final String ownerId;
  final DateTime createdAt;

  const Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.categoryId,
    required this.storeId,
    required this.ownerId,
    required this.createdAt,
  });

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: (map['product_id'] as num).toInt(),
      name: map['product_name'] as String,
      brand: map['brand'] as String?,
      categoryId: (map['category_id'] as num?)?.toInt(),
      storeId: (map['store_id'] as num?)?.toInt(),
      ownerId: map['owner_id'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
