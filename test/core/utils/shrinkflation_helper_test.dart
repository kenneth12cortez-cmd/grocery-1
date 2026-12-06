import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/core/utils/shrinkflation_helper.dart';
import 'package:flutter_application_1/features/price_reports/data/models/price_report_model.dart';

void main() {
  const helper = ShrinkflationHelper();

  PriceReport report({
    required DateTime date,
    required double price,
    required double totalSize,
    String baseUnit = 'g',
  }) {
    return PriceReport(
      productId: 7,
      storeId: 3,
      price: price,
      date: date.toIso8601String(),
      recordedAt: date,
      totalBaseSize: totalSize,
      baseUnit: baseUnit,
    );
  }

  test('detects shrinkflation', () {
    final oldReport = report(
      date: DateTime(2024, 1),
      price: 100,
      totalSize: 1000,
    );
    final newReport = report(
      date: DateTime(2024, 2),
      price: 100,
      totalSize: 900,
    );

    final alert = helper.detectLatestShrinkflation([newReport, oldReport]);
    expect(alert, isNotNull);
    expect(alert!.sizeDropPercent, closeTo(10, 0.0001));
    expect(alert.unitPriceIncreasePercent, closeTo(11.111, 0.001));
  });

  test('does not trigger for a normal price increase without size drop', () {
    final alert = helper.detectLatestShrinkflation([
      report(date: DateTime(2024, 1), price: 100, totalSize: 1000),
      report(date: DateTime(2024, 2), price: 120, totalSize: 1000),
    ]);
    expect(alert, isNull);
  });

  test('does not trigger for a proportional size and price discount', () {
    final alert = helper.detectLatestShrinkflation([
      report(date: DateTime(2024, 1), price: 100, totalSize: 1000),
      report(date: DateTime(2024, 2), price: 90, totalSize: 900),
    ]);
    expect(alert, isNull);
  });

  test('does not trigger for mismatched units', () {
    final alert = helper.detectLatestShrinkflation([
      report(
        date: DateTime(2024, 1),
        price: 100,
        totalSize: 1000,
        baseUnit: 'g',
      ),
      report(
        date: DateTime(2024, 2),
        price: 100,
        totalSize: 900,
        baseUnit: 'ml',
      ),
    ]);
    expect(alert, isNull);
  });
}
