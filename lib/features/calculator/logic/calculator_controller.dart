import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/utils/unit_converter.dart';
import '../data/models/calculation_history_item.dart';

class CalculatorController extends ChangeNotifier {
  static const _historyKey = 'calculator_recent_calculations';
  static const _maxHistoryItems = 10;

  final UnitConverter _unitConverter;

  CalculatorController({
    String price = '',
    String itemCount = '1',
    String sizePerItem = '',
    String measurement = 'g',
    this.totalPackMode = false,
    this._unitConverter = const UnitConverter(),
  }) : priceText = price,
       itemCountText = totalPackMode ? '1' : itemCount,
       sizePerItemText = sizePerItem,
       measurement = _selectableMeasurement(measurement);

  String priceText;
  String itemCountText;
  String sizePerItemText;
  String labelText = '';
  String measurement;
  bool totalPackMode;
  UnitCalculationResult? calculatedResult;
  String? priceError;
  String? itemCountError;
  String? sizeError;
  String? historyError;
  int inputRevision = 0;
  final List<CalculationHistoryItem> history = [];

  UnitCalculationResult get unitPricePreview {
    final sizeInput = double.tryParse(sizePerItemText.trim()) ?? 0;
    return _unitConverter.calculate(
      price: double.tryParse(priceText.trim()) ?? 0,
      itemCount: totalPackMode ? 1 : int.tryParse(itemCountText.trim()) ?? 0,
      sizePerItem: sizeInput,
      unit: measurement,
    );
  }

  bool get canSave => calculatedResult != null && _inputsAreValid;

  bool get _inputsAreValid {
    final price = double.tryParse(priceText.trim());
    final itemCount = totalPackMode ? 1 : int.tryParse(itemCountText.trim());
    final size = double.tryParse(sizePerItemText.trim());
    return price != null &&
        price.isFinite &&
        price > 0 &&
        itemCount != null &&
        itemCount >= 1 &&
        size != null &&
        size.isFinite &&
        size > 0 &&
        unitPricePreview.totalBaseSize.isFinite &&
        unitPricePreview.totalBaseSize > 0;
  }

  Future<void> loadHistory() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final stored = preferences.getString(_historyKey);
      if (stored == null) return;
      final decoded = jsonDecode(stored) as List<dynamic>;
      history
        ..clear()
        ..addAll(
          decoded
              .cast<Map<String, dynamic>>()
              .map(CalculationHistoryItem.fromJson)
              .take(_maxHistoryItems),
        );
    } on FormatException catch (error) {
      historyError = 'Could not read recent calculations: $error';
    } on TypeError catch (error) {
      historyError = 'Could not read recent calculations: $error';
    } on Exception catch (error) {
      historyError = 'Could not read recent calculations: $error';
    }
    notifyListeners();
  }

  bool calculate() {
    final price = double.tryParse(priceText.trim());
    final itemCount = totalPackMode ? 1 : int.tryParse(itemCountText.trim());
    final sizePerPack = double.tryParse(sizePerItemText.trim());

    priceError = price == null || !price.isFinite || price <= 0
        ? 'Enter a price greater than zero.'
        : null;
    itemCountError = itemCount == null || itemCount < 1
        ? 'Pack count must be at least 1.'
        : null;
    sizeError = sizePerPack == null || !sizePerPack.isFinite || sizePerPack <= 0
        ? totalPackMode
              ? 'Total size must be greater than zero.'
              : 'Size per pack must be greater than zero.'
        : null;

    if (priceError != null || itemCountError != null || sizeError != null) {
      calculatedResult = null;
      notifyListeners();
      return false;
    }

    final result = _unitConverter.calculate(
      price: price!,
      itemCount: totalPackMode ? 1 : itemCount!,
      sizePerItem: sizePerPack!,
      unit: measurement,
    );
    if (result.totalBaseSize <= 0 ||
        !result.totalBaseSize.isFinite ||
        result.displayUnitPrice == null) {
      sizeError = 'Select a supported unit and valid pack size.';
      calculatedResult = null;
      notifyListeners();
      return false;
    }

    calculatedResult = result;
    history.insert(
      0,
      CalculationHistoryItem(
        label: labelText.trim(),
        price: price,
        packCount: totalPackMode ? 1 : itemCount!,
        sizePerPack: sizePerPack,
        totalPackMode: totalPackMode,
        unit: measurement,
        totalBaseSize: result.totalBaseSize,
        baseUnitPrice: result.pricePerBaseUnit,
        normalizedUnitPrice: result.displayUnitPrice!,
        normalizedUnitLabel: result.displayUnitLabel,
        timestamp: DateTime.now(),
      ),
    );
    if (history.length > _maxHistoryItems) {
      history.removeRange(_maxHistoryItems, history.length);
    }
    historyError = null;
    notifyListeners();
    unawaited(_persistHistory());
    return true;
  }

  void clear() {
    priceText = '';
    itemCountText = '1';
    sizePerItemText = '';
    labelText = '';
    measurement = 'g';
    totalPackMode = false;
    calculatedResult = null;
    priceError = null;
    itemCountError = null;
    sizeError = null;
    inputRevision++;
    notifyListeners();
  }

  void loadCalculation(CalculationHistoryItem item) {
    priceText = _formatInput(item.price);
    itemCountText = item.totalPackMode ? '1' : item.packCount.toString();
    sizePerItemText = _formatInput(item.sizePerPack);
    totalPackMode = item.totalPackMode;
    measurement = _selectableMeasurement(item.unit);
    labelText = item.label;
    calculatedResult = null;
    priceError = null;
    itemCountError = null;
    sizeError = null;
    inputRevision++;
    notifyListeners();
  }

  Future<void> clearHistory() async {
    history.clear();
    historyError = null;
    notifyListeners();
    try {
      final preferences = await SharedPreferences.getInstance();
      if (!await preferences.remove(_historyKey)) {
        historyError = 'Recent calculation history could not be cleared.';
        notifyListeners();
      }
    } on Exception catch (error) {
      historyError = 'Could not clear recent calculations: $error';
      notifyListeners();
    }
  }

  Future<void> _persistHistory() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final saved = await preferences.setString(
        _historyKey,
        jsonEncode(history.map((item) => item.toJson()).toList()),
      );
      if (!saved) {
        historyError = 'Recent calculation history was not saved.';
        notifyListeners();
      }
    } on Exception catch (error) {
      historyError = 'Could not save recent calculations: $error';
      notifyListeners();
    }
  }

  String _formatInput(double value) =>
      value == value.roundToDouble() ? value.toInt().toString() : '$value';

  void _markStale() {
    calculatedResult = null;
    priceError = null;
    itemCountError = null;
    sizeError = null;
  }

  void setPriceText(String value) {
    priceText = value;
    _markStale();
    notifyListeners();
  }

  void setItemCountText(String value) {
    itemCountText = value;
    _markStale();
    notifyListeners();
  }

  void setSizePerItemText(String value) {
    sizePerItemText = value;
    _markStale();
    notifyListeners();
  }

  void setMeasurement(String value) {
    measurement = _selectableMeasurement(value);
    _markStale();
    notifyListeners();
  }

  void setTotalPackMode(bool value) {
    totalPackMode = value;
    if (value) itemCountText = '1';
    inputRevision++;
    _markStale();
    notifyListeners();
  }

  void setLabelText(String value) {
    labelText = value;
    _markStale();
    notifyListeners();
  }
}

String _selectableMeasurement(String value) {
  switch (value) {
    case 'g':
    case 'kg':
    case 'oz':
    case 'lb':
    case 'ml':
    case 'L':
    case 'fl oz':
      return value;
    default:
      return 'g';
  }
}
