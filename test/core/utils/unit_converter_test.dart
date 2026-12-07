import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/core/utils/unit_converter.dart';

void main() {
  const converter = UnitConverter();

  test('converts grams and kilograms to grams', () {
    final grams = converter.calculate(
      price: 50,
      itemCount: 1,
      sizePerItem: 500,
      unit: 'g',
    );
    final kilograms = converter.calculate(
      price: 100,
      itemCount: 1,
      sizePerItem: 0.5,
      unit: 'kg',
    );

    expect(grams.baseUnit, 'g');
    expect(grams.totalBaseSize, 500);
    expect(grams.displayUnitPrice, 10);
    expect(kilograms.baseUnit, 'g');
    expect(kilograms.totalBaseSize, 500);
  });

  test('converts milliliters and liters to milliliters', () {
    final ml = converter.calculate(
      price: 25,
      itemCount: 1,
      sizePerItem: 250,
      unit: 'ml',
    );
    final liters = converter.calculate(
      price: 100,
      itemCount: 1,
      sizePerItem: 1,
      unit: 'L',
    );

    expect(ml.baseUnit, 'ml');
    expect(ml.totalBaseSize, 250);
    expect(liters.baseUnit, 'ml');
    expect(liters.totalBaseSize, 1000);
  });

  test('compares ounces and pounds against metric weights', () {
    final ounces = converter.calculate(
      price: 28.3495,
      itemCount: 1,
      sizePerItem: 1,
      unit: 'oz',
    );
    final grams = converter.calculate(
      price: 28.3495,
      itemCount: 1,
      sizePerItem: 28.3495,
      unit: 'g',
    );
    final pounds = converter.calculate(
      price: 453.592,
      itemCount: 1,
      sizePerItem: 1,
      unit: 'lb',
    );
    final kilograms = converter.calculate(
      price: 453.592,
      itemCount: 1,
      sizePerItem: 0.453592,
      unit: 'kg',
    );

    expect(ounces.baseUnit, 'g');
    expect(ounces.totalBaseSize, 28.3495);
    expect(ounces.displayUnitLabel, '100g');
    expect(ounces.displayUnitPrice, grams.displayUnitPrice);
    expect(pounds.baseUnit, 'g');
    expect(pounds.totalBaseSize, 453.592);
    expect(pounds.displayUnitLabel, '100g');
    expect(pounds.displayUnitPrice, kilograms.displayUnitPrice);
  });

  test('compares fluid ounces against milliliters', () {
    final fluidOunces = converter.calculate(
      price: 29.5735,
      itemCount: 1,
      sizePerItem: 1,
      unit: 'fl oz',
    );
    final milliliters = converter.calculate(
      price: 29.5735,
      itemCount: 1,
      sizePerItem: 29.5735,
      unit: 'ml',
    );

    expect(fluidOunces.baseUnit, 'ml');
    expect(fluidOunces.totalBaseSize, 29.5735);
    expect(fluidOunces.displayUnitLabel, '100ml');
    expect(fluidOunces.displayUnitPrice, milliliters.displayUnitPrice);
  });

  test('keeps legacy piece measurements safe', () {
    final result = converter.calculate(
      price: 20,
      itemCount: 2,
      sizePerItem: 1,
      unit: 'pcs',
    );

    expect(result.baseUnit, 'pcs');
    expect(result.totalBaseSize, 2);
    expect(result.pricePerBaseUnit, 10);
    expect(result.displayUnitLabel, '1 pc');
  });

  test('calculates multi-pack totals', () {
    final result = converter.calculate(
      price: 120,
      itemCount: 2,
      sizePerItem: 0.5,
      unit: 'kg',
    );
    expect(result.totalBaseSize, 1000);
    expect(result.pricePerBaseUnit, 0.12);
    expect(result.displayUnitPrice, 12);
  });

  test('guards zero, negative, and invalid inputs', () {
    final zero = converter.calculate(
      price: 0,
      itemCount: 0,
      sizePerItem: -1,
      unit: 'kg',
    );
    final invalid = converter.calculate(
      price: double.nan,
      itemCount: 1,
      sizePerItem: double.infinity,
      unit: 'box',
    );

    expect(zero.totalBaseSize, 0);
    expect(zero.pricePerBaseUnit.isNaN, isFalse);
    expect(zero.pricePerBaseUnit.isInfinite, isFalse);
    expect(invalid.displayUnitPrice, isNull);
  });
}
