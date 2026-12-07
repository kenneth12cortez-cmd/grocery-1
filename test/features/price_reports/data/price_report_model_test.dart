import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/features/price_reports/data/models/price_report_model.dart';
import 'package:flutter_application_1/features/stores/data/models/product_model.dart';
import 'package:flutter_application_1/features/stores/data/models/store_model.dart';

void main() {
  test('maps database columns and numeric values', () {
    final recordedAt = DateTime.parse('2026-12-06T10:00:00Z');
    final report = PriceReport.fromMap({
      'id': 5,
      'owner_id': 'owner-1',
      'product_id': 10,
      'store_id': 3,
      'price': 200,
      'item_count': 2,
      'size_per_item': 0.5,
      'measurement': 'kg',
      'unit_price': 100,
      'total_size': 2,
      'recorded_at': recordedAt.toIso8601String(),
      'created_at': recordedAt
          .add(const Duration(minutes: 2))
          .toIso8601String(),
      'notes': 'Bulk pack',
    });

    expect(report.id, 5);
    expect(report.ownerId, 'owner-1');
    expect(report.productId, 10);
    expect(report.storeId, 3);
    expect(report.recordedAt, recordedAt);
    expect(report.totalSize, 2);
    expect(report.unitPrice, closeTo(100, 0.0001));
    expect(report.baseUnit, 'g');
    expect(report.notes, 'Bulk pack');
    expect(report.createdAt, recordedAt.add(const Duration(minutes: 2)));
  });

  test('maps joined product and store details from price records', () {
    final createdAt = DateTime.parse('2026-12-06T10:00:00Z');
    final report = PriceReport.fromMap({
      'owner_id': 'owner-1',
      'product_id': 10,
      'store_id': 3,
      'price': 200,
      'item_count': 2,
      'size_per_item': 0.5,
      'measurement': 'kg',
      'recorded_at': createdAt.toIso8601String(),
      'product': {
        'product_id': 10,
        'product_name': 'Rice',
        'brand': 'Grain Co',
        'category_id': 4,
        'owner_id': 'owner-1',
        'created_at': createdAt.toIso8601String(),
      },
      'store': {
        'id': 3,
        'name': 'Market',
        'owner_id': 'owner-1',
        'created_at': createdAt.toIso8601String(),
      },
    });

    expect(report.product, isA<Product>());
    expect(report.product?.name, 'Rice');
    expect(report.product?.brand, 'Grain Co');
    expect(report.product?.categoryId, 4);
    expect(report.store, isA<Store>());
    expect(report.store?.name, 'Market');
  });

  test('serializes inserts without generated columns', () {
    final recordedAt = DateTime.parse('2026-12-06T10:00:00Z');
    final report = PriceReport(
      productId: 10,
      storeId: 3,
      price: 200,
      itemCount: 2,
      sizePerItem: 0.5,
      measurement: 'kg',
      recordedAt: recordedAt,
      notes: 'Bulk pack',
    );

    final json = report.toInsertMap(ownerId: 'owner-1');
    expect(json, {
      'owner_id': 'owner-1',
      'product_id': 10,
      'store_id': 3,
      'price': 200,
      'item_count': 2,
      'size_per_item': 0.5,
      'measurement': 'kg',
      'unit_price': 0.2,
      'total_size': 1000,
      'notes': 'Bulk pack',
      'recorded_at': recordedAt.toIso8601String(),
    });
    expect(json, isNot(contains('id')));
    expect(json, isNot(contains('created_at')));
    expect(json['unit_price'], closeTo(0.2, 0.0001));
  });

  test('uses safe defaults for nullable database values', () {
    final report = PriceReport.fromMap({
      'id': null,
      'owner_id': null,
      'product_id': null,
      'store_id': null,
      'price': null,
      'item_count': null,
      'size_per_item': null,
      'measurement': null,
      'unit_price': null,
      'total_size': null,
      'recorded_at': null,
      'created_at': null,
      'notes': null,
    });

    expect(report.id, isNull);
    expect(report.ownerId, '');
    expect(report.productId, 0);
    expect(report.storeId, 0);
    expect(report.price, 0.0);
    expect(report.itemCount, 1);
    expect(report.sizePerItem, 1.0);
    expect(report.measurement, 'g');
    expect(report.unitPrice, 0.0);
    expect(report.totalSize, 0.0);
    expect(
      report.recordedAt,
      DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
    expect(
      report.createdAt,
      DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
    expect(report.notes, isNull);
  });

  test('keeps legacy piece measurements safe when parsing', () {
    final report = PriceReport.fromMap({
      'product_id': 10,
      'price': 20,
      'item_count': 2,
      'size_per_item': 1,
      'measurement': 'pcs',
      'unit_price': 10,
      'total_size': 2,
    });

    expect(report.measurement, 'pcs');
    expect(report.baseUnit, 'pcs');
    expect(report.totalBaseSize, 2);
    expect(report.unitPrice, 10);
  });

  test('safely parses numeric strings and ignores invalid database types', () {
    final report = PriceReport.fromMap({
      'id': '7',
      'owner_id': 11,
      'product_id': '10',
      'store_id': 'invalid',
      'price': '19.95',
      'item_count': 2.5,
      'size_per_item': false,
      'measurement': 5,
      'notes': 6,
      'recorded_at': 123,
    });

    expect(report.id, 7);
    expect(report.ownerId, '');
    expect(report.productId, 10);
    expect(report.storeId, 0);
    expect(report.price, 19.95);
    expect(report.itemCount, 1);
    expect(report.sizePerItem, 1);
    expect(report.measurement, 'g');
    expect(report.notes, isNull);
    expect(
      report.recordedAt,
      DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  });
}
