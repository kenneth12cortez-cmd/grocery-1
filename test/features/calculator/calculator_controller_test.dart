import 'package:flutter_application_1/features/calculator/logic/calculator_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('updates live unit prices when calculator inputs change', () {
    final controller = CalculatorController(
      price: '120',
      itemCount: '2',
      sizePerItem: '0.5',
      measurement: 'kg',
    );
    addTearDown(controller.dispose);

    expect(controller.unitPricePreview.pricePerBaseUnit, closeTo(0.12, 0.0001));
    expect(controller.unitPricePreview.displayUnitPrice, closeTo(12, 0.0001));

    controller.setMeasurement('ml');
    controller.setSizePerItemText('4');

    expect(controller.unitPricePreview.totalBaseSize, 8);
    expect(controller.unitPricePreview.pricePerBaseUnit, 15);
    expect(controller.unitPricePreview.displayUnitLabel, '100ml');
  });

  test('uses grams for defaults and unsupported legacy selections', () {
    final controller = CalculatorController(measurement: 'pcs');
    addTearDown(controller.dispose);

    expect(controller.measurement, 'g');
    controller.setMeasurement('pcs');
    expect(controller.measurement, 'g');
  });

  test('requires valid inputs and invalidates a calculation after edits', () {
    final controller = CalculatorController(
      price: '50',
      itemCount: '2',
      sizePerItem: '100',
    );
    addTearDown(controller.dispose);

    expect(controller.calculate(), isTrue);
    expect(controller.canSave, isTrue);
    expect(controller.calculatedResult?.totalBaseSize, 200);

    controller.setPriceText('0');
    expect(controller.canSave, isFalse);
    expect(controller.calculatedResult, isNull);
    expect(controller.calculate(), isFalse);
    expect(controller.priceError, 'Enter a price greater than zero.');

    controller.setPriceText('50');
    controller.setItemCountText('0');
    expect(controller.calculate(), isFalse);
    expect(controller.itemCountError, 'Pack count must be at least 1.');
  });

  test('total pack mode uses entered size once and restores from history', () {
    final controller = CalculatorController(
      price: '120',
      itemCount: '70',
      sizePerItem: '500',
      totalPackMode: true,
    );
    addTearDown(controller.dispose);

    expect(controller.itemCountText, '1');
    expect(controller.unitPricePreview.totalBaseSize, 500);
    expect(controller.unitPricePreview.displayUnitPrice, 24);
    expect(controller.calculate(), isTrue);
    expect(controller.history.first.totalPackMode, isTrue);
    expect(controller.history.first.packCount, 1);
    expect(controller.history.first.totalBaseSize, 500);

    controller.setTotalPackMode(false);
    controller.loadCalculation(controller.history.first);
    expect(controller.totalPackMode, isTrue);
    expect(controller.itemCountText, '1');
    expect(controller.sizePerItemText, '500');
  });

  test(
    'switching to total pack resets the count and switching back unlocks it',
    () {
      final controller = CalculatorController(itemCount: '8');
      addTearDown(controller.dispose);

      controller.setTotalPackMode(true);
      expect(controller.itemCountText, '1');
      expect(controller.totalPackMode, isTrue);

      controller.setTotalPackMode(false);
      controller.setItemCountText('4');
      expect(controller.itemCountText, '4');
      expect(controller.totalPackMode, isFalse);
    },
  );

  test('clears inputs and restores history values as uncalculated', () async {
    final controller = CalculatorController(
      price: '50',
      itemCount: '2',
      sizePerItem: '100',
    );
    addTearDown(controller.dispose);

    expect(controller.calculate(), isTrue);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(controller.history, hasLength(1));

    final item = controller.history.first;
    controller.clear();
    expect(controller.priceText, isEmpty);
    expect(controller.itemCountText, '1');
    expect(controller.canSave, isFalse);

    controller.loadCalculation(item);
    expect(controller.priceText, '50');
    expect(controller.itemCountText, '2');
    expect(controller.sizePerItemText, '100');
    expect(controller.calculatedResult, isNull);
  });
}
