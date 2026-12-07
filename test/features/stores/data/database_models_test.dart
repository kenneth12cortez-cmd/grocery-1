import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/features/stores/data/models/product_model.dart';
import 'package:flutter_application_1/features/stores/data/models/store_model.dart';

void main() {
  test('maps product fields and nullable values', () {
    final createdAt = DateTime.parse('2026-12-06T10:00:00Z');
    final product = Product.fromMap({
      'product_id': 7,
      'product_name': 'Apples',
      'brand': null,
      'category_id': 4,
      'owner_id': 'owner-1',
      'created_at': createdAt.toIso8601String(),
      'emoji': '🍎',
    });

    expect(product.id, 7);
    expect(product.name, 'Apples');
    expect(product.brand, isNull);
    expect(product.categoryId, 4);
    expect(product.ownerId, 'owner-1');
    expect(product.createdAt, createdAt);
    expect(product.emoji, '🍎');
    expect(product.displayEmoji, '🍎');
    expect(product.toMap()['emoji'], '🍎');
    expect(product.copyWith(emoji: '🍌').emoji, '🍌');
    expect(product.copyWith(clearEmoji: true).emoji, isNull);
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
      'emoji': '🏬',
    });

    expect(category.id, 4);
    expect(category.name, 'Produce');
    expect(store.id, 12);
    expect(store.name, 'Market');
    expect(store.ownerId, 'owner-1');
    expect(store.createdAt, createdAt);
    expect(store.emoji, '🏬');
    expect(store.displayEmoji, '🏬');
    expect(store.toMap()['emoji'], '🏬');
    expect(store.copyWith(emoji: '🛒').emoji, '🛒');
    expect(store.copyWith(clearEmoji: true).emoji, isNull);
  });

  test(
    'uses safe defaults for missing product, category, and store values',
    () {
      final epoch = DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
      final product = Product.fromMap({
        'product_id': null,
        'product_name': null,
        'brand': null,
        'category_id': null,
        'owner_id': null,
        'created_at': null,
        'emoji': null,
      });
      final category = ProductCategory.fromMap({
        'category_id': null,
        'category_name': null,
      });
      final store = Store.fromMap({
        'id': null,
        'name': null,
        'owner_id': null,
        'created_at': null,
        'emoji': null,
      });

      expect(product.id, 0);
      expect(product.name, 'Unnamed Product');
      expect(product.brand, isNull);
      expect(product.categoryId, isNull);
      expect(product.ownerId, '');
      expect(product.createdAt, epoch);
      expect(product.displayEmoji, '🛒');
      expect(category.id, 0);
      expect(category.name, 'Uncategorized');
      expect(store.id, 0);
      expect(store.name, 'Unnamed Store');
      expect(store.ownerId, '');
      expect(store.createdAt, epoch);
      expect(store.displayEmoji, '🏪');
    },
  );

  test('does not throw when database values have unexpected JSON types', () {
    final product = Product.fromMap({
      'product_id': 'invalid',
      'product_name': 12,
      'brand': 42,
      'category_id': 2.5,
      'owner_id': 17,
      'created_at': 123,
      'emoji': 42,
    });
    final store = Store.fromMap({
      'id': '8',
      'name': false,
      'owner_id': 17,
      'created_at': 123,
      'emoji': 42,
    });

    expect(product.id, 0);
    expect(product.name, 'Unnamed Product');
    expect(product.brand, isNull);
    expect(product.emoji, isNull);
    expect(product.displayEmoji, '🛒');
    expect(product.categoryId, isNull);
    expect(product.ownerId, '');
    expect(
      product.createdAt,
      DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
    expect(store.id, 8);
    expect(store.name, 'Unnamed Store');
    expect(store.ownerId, '');
    expect(store.emoji, isNull);
    expect(store.displayEmoji, '🏪');
  });

  test('uses defaults when emoji values are empty', () {
    final product = Product.fromMap({'emoji': ''});
    final store = Store.fromMap({'emoji': '  '});

    expect(product.displayEmoji, '🛒');
    expect(store.displayEmoji, '🏪');
  });
}
