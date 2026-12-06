import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/features/calculator/logic/calculator_controller.dart';

void main() {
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

    controller.setMeasurement('pcs');
    controller.setSizePerItemText('4');

    expect(controller.unitPricePreview.totalBaseSize, 8);
    expect(controller.unitPricePreview.pricePerBaseUnit, 15);
    expect(controller.unitPricePreview.displayUnitLabel, '1 pc');
  });
}
