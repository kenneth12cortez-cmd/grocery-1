import 'package:flutter/foundation.dart';

import '../../../core/utils/unit_converter.dart';

class CalculatorController extends ChangeNotifier {
  final UnitConverter _unitConverter;

  CalculatorController({
    String price = '',
    String itemCount = '1',
    String sizePerItem = '1',
    this.measurement = 'g',
    this._unitConverter = const UnitConverter(),
  }) : priceText = price,
       itemCountText = itemCount,
       sizePerItemText = sizePerItem;

  String priceText;
  String itemCountText;
  String sizePerItemText;
  String measurement;

  UnitCalculationResult get unitPricePreview => _unitConverter.calculate(
    price: double.tryParse(priceText.trim()) ?? 0,
    itemCount: int.tryParse(itemCountText.trim()) ?? 0,
    sizePerItem: double.tryParse(sizePerItemText.trim()) ?? 0,
    unit: measurement,
  );

  void setPriceText(String value) {
    priceText = value;
    notifyListeners();
  }

  void setItemCountText(String value) {
    itemCountText = value;
    notifyListeners();
  }

  void setSizePerItemText(String value) {
    sizePerItemText = value;
    notifyListeners();
  }

  void setMeasurement(String value) {
    measurement = value;
    notifyListeners();
  }
}
