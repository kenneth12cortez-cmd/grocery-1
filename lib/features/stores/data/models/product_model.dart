import '../../../../core/utils/database_value_parser.dart';

class ProductCategory {
  final int id;
  final String name;

  const ProductCategory({required this.id, required this.name});

  factory ProductCategory.fromMap(Map<String, dynamic> map) {
    return ProductCategory(
      id: DatabaseValueParser.integer(map['category_id']) ?? 0,
      name: DatabaseValueParser.string(map['category_name']) ?? 'Uncategorized',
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
    final createdAt =
        DatabaseValueParser.dateTime(map['created_at']) ??
        DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
    return Product(
      id: DatabaseValueParser.integer(map['product_id']) ?? 0,
      name:
          DatabaseValueParser.string(map['product_name']) ?? 'Unnamed Product',
      brand: DatabaseValueParser.string(map['brand']),
      categoryId: DatabaseValueParser.integer(map['category_id']),
      storeId: DatabaseValueParser.integer(map['store_id']),
      ownerId: DatabaseValueParser.string(map['owner_id']) ?? '',
      createdAt: createdAt,
    );
  }
}
