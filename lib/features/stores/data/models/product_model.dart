class ProductCategory {
  final int id;
  final String name;

  const ProductCategory({required this.id, required this.name});

  factory ProductCategory.fromJson(Map<String, dynamic> json) {
    return ProductCategory(
      id: json['category_id'] as int,
      name: json['category_name'] as String,
    );
  }
}

class Product {
  final int id;
  final String name;
  final String brand;
  final int categoryId;

  const Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.categoryId,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['product_id'] as int,
      name: json['product_name'] as String,
      brand: json['brand']?.toString() ?? '',
      categoryId: json['category_id'] as int,
    );
  }
}
