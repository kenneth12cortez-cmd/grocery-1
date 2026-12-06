import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/features/stores/data/models/product_model.dart';
import 'package:flutter_application_1/features/stores/data/models/store_model.dart';

void main() {
  test('maps product fields and nullable foreign keys', () {
    final createdAt = DateTime.parse('2026-12-06T10:00:00Z');
    final product = Product.fromMap({
      'product_id': 7,
      'product_name': 'Apples',
      'brand': null,
      'category_id': null,
      'store_id': 2,
      'owner_id': 'owner-1',
      'created_at': createdAt.toIso8601String(),
    });

    expect(product.id, 7);
    expect(product.name, 'Apples');
    expect(product.brand, isNull);
    expect(product.categoryId, isNull);
    expect(product.storeId, 2);
    expect(product.ownerId, 'owner-1');
    expect(product.createdAt, createdAt);
  });

  test('maps category and store schema fields', () {
    final createdAt = DateTime.parse('2026-12-06T10:00:00Z');
    final category = ProductCategory.fromMap({
      'category_id': 4,
      'category_name': 'Produce',
    });
    final store = Store.fromMap({
      'id': 12,
      'name': 'Market',
      'owner_id': 'owner-1',
      'created_at': createdAt.toIso8601String(),
    });

    expect(category.id, 4);
    expect(category.name, 'Produce');
    expect(store.id, 12);
    expect(store.name, 'Market');
    expect(store.ownerId, 'owner-1');
    expect(store.createdAt, createdAt);
  });
}
