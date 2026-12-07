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
  final String ownerId;
  final DateTime createdAt;
  final String? emoji;

  const Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.categoryId,
    required this.ownerId,
    required this.createdAt,
    this.emoji,
  });

  String get displayEmoji {
    final value = emoji?.trim();
    return value == null || value.isEmpty ? '🛒' : value;
  }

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
      ownerId: DatabaseValueParser.string(map['owner_id']) ?? '',
      createdAt: createdAt,
      emoji: DatabaseValueParser.string(map['emoji']),
    );
  }

  Map<String, dynamic> toMap() => {
    'product_id': id,
    'product_name': name,
    'brand': brand,
    'category_id': categoryId,
    'owner_id': ownerId,
    'created_at': createdAt.toIso8601String(),
    'emoji': emoji,
  };

  Product copyWith({
    int? id,
    String? name,
    String? brand,
    int? categoryId,
    String? ownerId,
    DateTime? createdAt,
    String? emoji,
    bool clearEmoji = false,
  }) => Product(
    id: id ?? this.id,
    name: name ?? this.name,
    brand: brand ?? this.brand,
    categoryId: categoryId ?? this.categoryId,
    ownerId: ownerId ?? this.ownerId,
    createdAt: createdAt ?? this.createdAt,
    emoji: clearEmoji ? null : emoji ?? this.emoji,
  );
}
