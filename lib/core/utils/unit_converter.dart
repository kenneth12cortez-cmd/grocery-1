class UnitCalculationResult {
  final double totalBaseSize;
  final String baseUnit;
  final double pricePerBaseUnit;
  final double? displayUnitPrice;
  final String displayUnitLabel;

  const UnitCalculationResult({
    required this.totalBaseSize,
    required this.baseUnit,
    required this.pricePerBaseUnit,
    required this.displayUnitPrice,
    required this.displayUnitLabel,
  });
}

class UnitConverter {
  const UnitConverter();

  UnitCalculationResult convert({
    required double price,
    required int itemCount,
    required double sizePerItem,
    required String unit,
  }) {
    return calculate(
      price: price,
      itemCount: itemCount,
      sizePerItem: sizePerItem,
      unit: unit,
    );
  }

  UnitCalculationResult calculate({
    required double price,
    required int itemCount,
    required double sizePerItem,
    required String unit,
  }) {
    final normalizedPrice = _positiveFinite(price) ? price : 0.0;
    final normalizedCount = itemCount > 0 ? itemCount : 0;
    final normalizedSize = _positiveFinite(sizePerItem) ? sizePerItem : 0.0;
    final normalizedUnit = unit.trim();

    double multiplier;
    String baseUnit;
    if (normalizedUnit == 'g') {
      multiplier = 1;
      baseUnit = 'g';
    } else if (normalizedUnit == 'kg') {
      multiplier = 1000;
      baseUnit = 'g';
    } else if (normalizedUnit == 'oz') {
      multiplier = 28.3495;
      baseUnit = 'g';
    } else if (normalizedUnit == 'lb') {
      multiplier = 453.592;
      baseUnit = 'g';
    } else if (normalizedUnit == 'ml') {
      multiplier = 1;
      baseUnit = 'ml';
    } else if (normalizedUnit == 'L' || normalizedUnit == 'l') {
      multiplier = 1000;
      baseUnit = 'ml';
    } else if (normalizedUnit == 'fl oz') {
      multiplier = 29.5735;
      baseUnit = 'ml';
    } else if (normalizedUnit == 'pcs') {
      multiplier = 1;
      baseUnit = 'pcs';
    } else {
      multiplier = 0;
      baseUnit = '';
    }

    final totalBaseSize = baseUnit.isEmpty
        ? 0.0
        : normalizedCount * normalizedSize * multiplier;
    final pricePerBaseUnit =
        normalizedPrice > 0 && totalBaseSize > 0 && totalBaseSize.isFinite
        ? normalizedPrice / totalBaseSize
        : 0.0;

    if (baseUnit == 'pcs') {
      return UnitCalculationResult(
        totalBaseSize: totalBaseSize,
        baseUnit: baseUnit,
        pricePerBaseUnit: pricePerBaseUnit,
        displayUnitPrice: pricePerBaseUnit,
        displayUnitLabel: '1 pc',
      );
    }
    if (baseUnit == 'g' || baseUnit == 'ml') {
      return UnitCalculationResult(
        totalBaseSize: totalBaseSize,
        baseUnit: baseUnit,
        pricePerBaseUnit: pricePerBaseUnit,
        displayUnitPrice: pricePerBaseUnit * 100,
        displayUnitLabel: '100$baseUnit',
      );
    }
    return const UnitCalculationResult(
      totalBaseSize: 0,
      baseUnit: '',
      pricePerBaseUnit: 0,
      displayUnitPrice: null,
      displayUnitLabel: '',
    );
  }

  bool _positiveFinite(double value) => value.isFinite && value > 0;
}
