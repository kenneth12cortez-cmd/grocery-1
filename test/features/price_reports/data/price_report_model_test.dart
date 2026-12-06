import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/features/price_reports/data/models/price_report_model.dart';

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
      'created_at': recordedAt.add(const Duration(minutes: 2)).toIso8601String(),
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
}
