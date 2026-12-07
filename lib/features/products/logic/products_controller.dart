import 'package:flutter/foundation.dart';

import '../../../core/utils/shrinkflation_helper.dart';
import '../../../core/utils/unit_converter.dart';
import '../../price_reports/data/models/price_report_model.dart';
import '../../stores/data/models/product_model.dart';
import '../../stores/data/models/store_model.dart';
import '../data/products_repository.dart';

class ProductPriceValue {
  final PriceReport report;
  final UnitCalculationResult calculation;
  final String storeName;
  final String packBreakdown;

  const ProductPriceValue({
    required this.report,
    required this.calculation,
    required this.storeName,
    required this.packBreakdown,
  });
}

class ProductStoreComparison extends ProductPriceValue {
  final double? moreExpensivePercent;
  final bool isBestValue;

  const ProductStoreComparison({
    required super.report,
    required super.calculation,
    required super.storeName,
    required super.packBreakdown,
    required this.moreExpensivePercent,
    required this.isBestValue,
  });
}

class ProductHistoryEntry extends ProductPriceValue {
  final String? changeLabel;
  final bool isShrinkflation;

  const ProductHistoryEntry({
    required super.report,
    required super.calculation,
    required super.storeName,
    required super.packBreakdown,
    required this.changeLabel,
    required this.isShrinkflation,
  });
}

class ProductSummary {
  final ProductPriceValue? bestPrice;
  final int storeCount;
  final double? savingsVsHighestPercent;
  final String? unitLabel;
  final bool shrinkflationDetected;

  const ProductSummary({
    required this.bestPrice,
    required this.storeCount,
    required this.savingsVsHighestPercent,
    required this.unitLabel,
    required this.shrinkflationDetected,
  });

  bool get hasActivePrices => storeCount > 0;

  String get priceStatusLabel =>
      hasActivePrices ? '' : 'No active prices logged';

  String get trackedStoresLabel =>
      'Tracked at $storeCount ${storeCount == 1 ? 'store' : 'stores'}';
}

class ProductComparisonMetrics {
  final ProductStoreComparison? lowestCurrent;
  final double? averageUnitPrice;
  final double? maxSpreadPercent;
  final int storeCount;
  final String? unitLabel;

  const ProductComparisonMetrics({
    required this.lowestCurrent,
    required this.averageUnitPrice,
    required this.maxSpreadPercent,
    required this.storeCount,
    required this.unitLabel,
  });
}

class ProductsController extends ChangeNotifier {
  final ProductsRepository _repository;
  bool _disposed = false;

  ProductsController({ProductsRepository? repository})
    : _repository = repository ?? ProductsRepository();

  List<Product> products = [];
  List<ProductCategory> categories = [];
  List<Store> stores = [];
  List<PriceReport> reports = [];
  bool isLoading = false;
  String? error;
  String searchQuery = '';

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> loadProducts() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      products = await _repository.fetchProducts();
      categories = await _repository.fetchCategories();
      stores = await _repository.fetchStores();
      reports = await _repository.fetchPriceRecords();
    } catch (exception) {
      error = exception.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void setSearchQuery(String query) {
    searchQuery = query;
    notifyListeners();
  }

  List<Product> get filteredProducts {
    final query = searchQuery.trim().toLowerCase();
    if (query.isEmpty) return products;
    return products
        .where(
          (product) =>
              product.name.toLowerCase().contains(query) ||
              (product.brand?.toLowerCase().contains(query) ?? false) ||
              categoryNameForProduct(product).toLowerCase().contains(query),
        )
        .toList(growable: false);
  }

  String categoryNameForProduct(Product product) {
    for (final category in categories) {
      if (category.id == product.categoryId) return category.name;
    }
    return 'Uncategorized';
  }

  ProductSummary summaryForProduct(Product product) {
    final productReports = reports
        .where((report) => report.productId == product.id)
        .toList(growable: false);
    final currentValues = _currentPriceValues(productReports, stores);
    final comparableValues = _comparableValues(currentValues);
    final lowest = comparableValues.isEmpty ? null : comparableValues.first;
    final highest = comparableValues.isEmpty ? null : comparableValues.last;
    final savingsVsHighestPercent =
        comparableValues.length > 1 &&
            lowest != null &&
            highest != null &&
            highest.calculation.displayUnitPrice! > 0
        ? ((highest.calculation.displayUnitPrice! -
                      lowest.calculation.displayUnitPrice!) /
                  highest.calculation.displayUnitPrice!) *
              100
        : null;

    return ProductSummary(
      bestPrice: lowest,
      storeCount: _latestReportsByStore(productReports).length,
      savingsVsHighestPercent: savingsVsHighestPercent,
      unitLabel: lowest?.calculation.displayUnitLabel,
      shrinkflationDetected: _hasShrinkflationOnLatestStoreRecords(
        productReports,
      ),
    );
  }

  ProductPriceValue? bestPriceForProduct(Product product) =>
      summaryForProduct(product).bestPrice;

  int storeCoverageForProduct(Product product) =>
      summaryForProduct(product).storeCount;

  ProductPriceValue priceValueFor(PriceReport report) => _priceValue(report);

  ProductPriceValue _priceValue(PriceReport report) =>
      _buildPriceValue(report, stores);
}

class ProductDetailsController extends ChangeNotifier {
  Product product;
  final ProductsRepository _repository;
  final ShrinkflationHelper _shrinkflationHelper;
  bool _disposed = false;

  ProductDetailsController({
    required this.product,
    ProductsRepository? repository,
    this._shrinkflationHelper = const ShrinkflationHelper(),
  }) : _repository = repository ?? ProductsRepository();

  List<Store> stores = [];
  List<ProductCategory> categories = [];
  List<PriceReport> reports = [];
  List<ProductStoreComparison> comparisons = [];
  List<ProductHistoryEntry> history = [];
  ProductComparisonMetrics metrics = const ProductComparisonMetrics(
    lowestCurrent: null,
    averageUnitPrice: null,
    maxSpreadPercent: null,
    storeCount: 0,
    unitLabel: null,
  );
  bool isLoading = false;
  String? error;
  bool isMutating = false;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> loadDetails() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      stores = await _repository.fetchStores();
      reports = await _repository.fetchPriceRecords(productId: product.id);
      _buildComparisons();
      _buildHistory();
    } catch (exception) {
      error = exception.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<List<ProductCategory>?> loadCategories() async {
    try {
      categories = await _repository.fetchCategories();
      notifyListeners();
      return categories;
    } catch (exception) {
      error = exception.toString();
      notifyListeners();
      return null;
    }
  }

  Future<bool> updateProduct({
    required String name,
    required String? brand,
    required int? categoryId,
    String? emoji,
  }) async {
    if (isMutating) return false;
    isMutating = true;
    error = null;
    notifyListeners();
    try {
      product = await _repository.updateProduct(
        productId: product.id,
        name: name,
        brand: brand,
        categoryId: categoryId,
        emoji: emoji,
      );
      return true;
    } catch (exception) {
      error = exception.toString();
      return false;
    } finally {
      isMutating = false;
      notifyListeners();
    }
  }

  Future<bool> updatePriceEntry({
    required PriceReport entry,
    required int storeId,
    required double price,
    required int itemCount,
    required double sizePerItem,
    required String measurement,
  }) async {
    if (isMutating) return false;
    if (entry.id == null) {
      error = 'An existing price entry ID is required.';
      notifyListeners();
      return false;
    }
    if (!stores.any((store) => store.id == storeId)) {
      error = 'Select a store.';
      notifyListeners();
      return false;
    }
    if (!price.isFinite || price <= 0) {
      error = 'Price must be greater than zero.';
      notifyListeners();
      return false;
    }
    if (itemCount < 1) {
      error = 'Item count must be at least one.';
      notifyListeners();
      return false;
    }
    if (!sizePerItem.isFinite || sizePerItem <= 0) {
      error = 'Size must be greater than zero.';
      notifyListeners();
      return false;
    }

    isMutating = true;
    error = null;
    notifyListeners();
    try {
      final updatedEntry = _repository.recalculatePriceEntry(
        entry: entry,
        storeId: storeId,
        price: price,
        itemCount: itemCount,
        sizePerItem: sizePerItem,
        measurement: measurement,
      );
      await _repository.updatePriceEntry(updatedEntry);
      await loadDetails();
      return true;
    } catch (exception) {
      error = exception.toString();
      return false;
    } finally {
      isMutating = false;
      notifyListeners();
    }
  }

  Future<bool> deletePriceEntry(PriceReport entry) async {
    final id = entry.id;
    if (id == null) {
      error = 'An existing price entry ID is required.';
      notifyListeners();
      return false;
    }
    if (isMutating) return false;
    isMutating = true;
    error = null;
    notifyListeners();
    try {
      await _repository.deletePriceEntry(id);
      await loadDetails();
      return true;
    } catch (exception) {
      error = exception.toString();
      return false;
    } finally {
      isMutating = false;
      notifyListeners();
    }
  }

  Future<int?> priceRecordCount() async {
    try {
      return await _repository.countProductPriceRecords(product.id);
    } catch (exception) {
      error = exception.toString();
      notifyListeners();
      return null;
    }
  }

  Future<bool> deleteProduct() async {
    if (isMutating) return false;
    isMutating = true;
    error = null;
    notifyListeners();
    try {
      await _repository.deleteProduct(product.id);
      return true;
    } catch (exception) {
      error = exception.toString();
      return false;
    } finally {
      isMutating = false;
      notifyListeners();
    }
  }

  void _buildComparisons() {
    final values = _currentPriceValues(reports, stores);

    final bestPrice = values.isEmpty
        ? null
        : values.first.calculation.displayUnitPrice;
    comparisons = [
      for (var index = 0; index < values.length; index++)
        ProductStoreComparison(
          report: values[index].report,
          calculation: values[index].calculation,
          storeName: values[index].storeName,
          packBreakdown: values[index].packBreakdown,
          isBestValue: index == 0 && (bestPrice ?? 0) > 0,
          moreExpensivePercent:
              bestPrice != null &&
                  bestPrice > 0 &&
                  values[index].calculation.displayUnitPrice != null
              ? ((values[index].calculation.displayUnitPrice! - bestPrice) /
                        bestPrice) *
                    100
              : null,
        ),
    ];
    _buildMetrics(values);
  }

  void _buildMetrics(List<ProductPriceValue> values) {
    final comparableValues = _comparableValues(values);
    final lowest = comparableValues.isEmpty ? null : comparableValues.first;
    final highest = comparableValues.isEmpty ? null : comparableValues.last;
    final averageUnitPrice = comparableValues.isEmpty
        ? null
        : comparableValues
                  .map((value) => value.calculation.displayUnitPrice!)
                  .reduce((sum, price) => sum + price) /
              comparableValues.length;
    metrics = ProductComparisonMetrics(
      lowestCurrent: lowest == null
          ? null
          : comparisons.firstWhere(
              (comparison) => identical(comparison.report, lowest.report),
            ),
      averageUnitPrice: averageUnitPrice,
      maxSpreadPercent:
          comparableValues.length > 1 &&
              lowest != null &&
              highest != null &&
              lowest.calculation.displayUnitPrice! > 0
          ? ((highest.calculation.displayUnitPrice! -
                        lowest.calculation.displayUnitPrice!) /
                    lowest.calculation.displayUnitPrice!) *
                100
          : null,
      storeCount: _latestReportsByStore(reports).length,
      unitLabel: lowest?.calculation.displayUnitLabel,
    );
  }

  void _buildHistory() {
    final reportsByStore = <int, List<PriceReport>>{};
    for (final report in reports) {
      reportsByStore.putIfAbsent(report.storeId, () => []).add(report);
    }
    final shrinkflationByCurrent = <PriceReport, ShrinkflationAlert>{};
    final previousByCurrent = <PriceReport, PriceReport>{};
    for (final storeReports in reportsByStore.values) {
      storeReports.sort((a, b) => _compareDate(a, b));
      for (var index = 1; index < storeReports.length; index++) {
        previousByCurrent[storeReports[index]] = storeReports[index - 1];
      }
      for (final alert in _shrinkflationHelper.detectAllShrinkflationEvents(
        storeReports,
      )) {
        shrinkflationByCurrent[alert.current] = alert;
      }
    }

    final newestFirst = [...reports]..sort((a, b) => _compareDate(b, a));
    history = newestFirst
        .map((report) {
          final value = _buildPriceValue(report, stores);
          final alert = shrinkflationByCurrent[report];
          final previous = previousByCurrent[report];
          return ProductHistoryEntry(
            report: report,
            calculation: value.calculation,
            storeName: value.storeName,
            packBreakdown: value.packBreakdown,
            isShrinkflation: alert != null,
            changeLabel:
                alert?.summaryMessage ?? _priceChange(previous, report),
          );
        })
        .toList(growable: false);
  }

  String? _priceChange(PriceReport? previous, PriceReport current) {
    if (previous == null) return null;
    final priorCalculation = const UnitConverter().calculate(
      price: previous.price,
      itemCount: previous.itemCount,
      sizePerItem: previous.sizePerItem,
      unit: previous.measurement,
    );
    final currentCalculation = const UnitConverter().calculate(
      price: current.price,
      itemCount: current.itemCount,
      sizePerItem: current.sizePerItem,
      unit: current.measurement,
    );
    if (priorCalculation.baseUnit == currentCalculation.baseUnit &&
        priorCalculation.totalBaseSize != currentCalculation.totalBaseSize) {
      return 'Pack size changed from '
          '${_formatNumber(priorCalculation.totalBaseSize)}'
          '${priorCalculation.baseUnit} to '
          '${_formatNumber(currentCalculation.totalBaseSize)}'
          '${currentCalculation.baseUnit}';
    }
    if (previous.price != current.price) {
      final delta = current.price - previous.price;
      return 'Shelf price ${delta > 0 ? 'up' : 'down'} '
          '${_currency(delta.abs())}';
    }
    final priorUnitPrice = priorCalculation.displayUnitPrice;
    final currentUnitPrice = currentCalculation.displayUnitPrice;
    if (priorUnitPrice != null &&
        currentUnitPrice != null &&
        priorUnitPrice > 0 &&
        priorCalculation.baseUnit == currentCalculation.baseUnit &&
        priorUnitPrice != currentUnitPrice) {
      final delta =
          ((currentUnitPrice - priorUnitPrice) / priorUnitPrice) * 100;
      return 'Unit price ${delta > 0 ? 'up' : 'down'} '
          '${delta.abs().toStringAsFixed(1)}%';
    }
    return null;
  }
}

List<ProductPriceValue> _currentPriceValues(
  List<PriceReport> reports,
  List<Store> stores,
) {
  final values = _latestReportsByStore(reports).values
      .map((report) => _buildPriceValue(report, stores))
      .toList();
  values.sort((a, b) {
    final aPrice = a.calculation.displayUnitPrice;
    final bPrice = b.calculation.displayUnitPrice;
    if (aPrice == null || aPrice <= 0) {
      if (bPrice == null || bPrice <= 0) {
        return a.report.storeId.compareTo(b.report.storeId);
      }
      return 1;
    }
    if (bPrice == null || bPrice <= 0) return -1;
    final result = aPrice.compareTo(bPrice);
    return result == 0 ? a.report.storeId.compareTo(b.report.storeId) : result;
  });
  return values;
}

List<ProductPriceValue> _comparableValues(List<ProductPriceValue> values) {
  final validValues = values
      .where(
        (value) =>
            value.calculation.displayUnitPrice != null &&
            value.calculation.displayUnitPrice! > 0,
      )
      .toList(growable: false);
  if (validValues.isEmpty) return const [];
  final unitLabel = validValues.first.calculation.displayUnitLabel;
  return validValues
      .where((value) => value.calculation.displayUnitLabel == unitLabel)
      .toList(growable: false);
}

Map<int, PriceReport> _latestReportsByStore(List<PriceReport> reports) {
  final latestByStore = <int, PriceReport>{};
  for (final report in reports) {
    final previous = latestByStore[report.storeId];
    if (previous == null || _isNewer(report, previous)) {
      latestByStore[report.storeId] = report;
    }
  }
  return latestByStore;
}

bool _hasShrinkflationOnLatestStoreRecords(List<PriceReport> reports) {
  final reportsByStore = <int, List<PriceReport>>{};
  for (final report in reports) {
    reportsByStore.putIfAbsent(report.storeId, () => []).add(report);
  }

  const helper = ShrinkflationHelper();
  for (final storeReports in reportsByStore.values) {
    final latest = _latestReportsByStore(storeReports).values.single;
    final chronological = [...storeReports]
      ..sort((a, b) {
        final dateCompare = _compareDate(a, b);
        if (dateCompare != 0) return dateCompare;
        return (a.id ?? 0).compareTo(b.id ?? 0);
      });
    final events = helper.detectAllShrinkflationEvents(chronological);
    if (events.any((event) => identical(event.current, latest))) return true;
  }
  return false;
}

ProductPriceValue _buildPriceValue(PriceReport report, List<Store> stores) {
  final calculation = const UnitConverter().calculate(
    price: report.price,
    itemCount: report.itemCount,
    sizePerItem: report.sizePerItem,
    unit: report.measurement,
  );
  Store? store;
  for (final candidate in stores) {
    if (candidate.id == report.storeId) {
      store = candidate;
      break;
    }
  }
  return ProductPriceValue(
    report: report,
    calculation: calculation,
    storeName: store?.name ?? report.store?.name ?? 'Store ${report.storeId}',
    packBreakdown: _packBreakdown(report, calculation),
  );
}

bool _isNewer(PriceReport a, PriceReport b) {
  final dateCompare = _compareDate(a, b);
  if (dateCompare != 0) return dateCompare > 0;
  return (a.id ?? 0) > (b.id ?? 0);
}

int _compareDate(PriceReport a, PriceReport b) {
  final recordedCompare = a.recordedAt.compareTo(b.recordedAt);
  if (recordedCompare != 0) return recordedCompare;
  return (a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0)).compareTo(
    b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0),
  );
}

String _packBreakdown(PriceReport report, UnitCalculationResult calculation) {
  if (calculation.baseUnit.isEmpty) {
    return '${report.itemCount} × ${_formatNumber(report.sizePerItem)}'
        '${report.measurement}';
  }
  if (report.itemCount <= 1) {
    return '${_formatNumber(calculation.totalBaseSize)}'
        '${calculation.baseUnit}';
  }
  return '${report.itemCount} × ${_formatNumber(report.sizePerItem)}'
      '${report.measurement} = '
      '${_formatNumber(calculation.totalBaseSize)}${calculation.baseUnit}';
}

String _formatNumber(double number) => number
    .toStringAsFixed(2)
    .replaceFirst(RegExp(r'0+$'), '')
    .replaceFirst(RegExp(r'\.$'), '');

String _currency(double amount) => '₱${amount.toStringAsFixed(2)}';
