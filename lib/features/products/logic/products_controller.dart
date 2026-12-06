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

  ProductPriceValue? bestPriceForProduct(Product product) {
    final latestByStore = <int, PriceReport>{};
    for (final report in reports.where(
      (entry) => entry.productId == product.id,
    )) {
      final previous = latestByStore[report.storeId];
      if (previous == null || _isNewer(report, previous)) {
        latestByStore[report.storeId] = report;
      }
    }
    final entries = latestByStore.values
        .map(_priceValue)
        .where(
          (value) =>
              value.calculation.displayUnitPrice != null &&
              value.calculation.displayUnitPrice! > 0,
        )
        .toList(growable: false);
    if (entries.isEmpty) return null;
    entries.sort(
      (a, b) => a.calculation.displayUnitPrice!.compareTo(
        b.calculation.displayUnitPrice!,
      ),
    );
    return entries.first;
  }

  int storeCoverageForProduct(Product product) => reports
      .where((report) => report.productId == product.id)
      .map((report) => report.storeId)
      .toSet()
      .length;

  ProductPriceValue priceValueFor(PriceReport report) => _priceValue(report);

  ProductPriceValue _priceValue(PriceReport report) {
    final calculation = const UnitConverter().calculate(
      price: report.price,
      itemCount: report.itemCount,
      sizePerItem: report.sizePerItem,
      unit: report.measurement,
    );
    final store = _storeForId(report.storeId);
    return ProductPriceValue(
      report: report,
      calculation: calculation,
      storeName: store?.name ?? report.store?.name ?? 'Store ${report.storeId}',
      packBreakdown: _packBreakdown(report, calculation),
    );
  }

  Store? _storeForId(int id) {
    for (final store in stores) {
      if (store.id == id) return store;
    }
    return null;
  }
}

class ProductDetailsController extends ChangeNotifier {
  final Product product;
  final ProductsRepository _repository;
  final ShrinkflationHelper _shrinkflationHelper;
  bool _disposed = false;

  ProductDetailsController({
    required this.product,
    ProductsRepository? repository,
    this._shrinkflationHelper = const ShrinkflationHelper(),
  }) : _repository = repository ?? ProductsRepository();

  List<Store> stores = [];
  List<PriceReport> reports = [];
  List<ProductStoreComparison> comparisons = [];
  List<ProductHistoryEntry> history = [];
  bool isLoading = false;
  String? error;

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

  void _buildComparisons() {
    final latestByStore = <int, PriceReport>{};
    for (final report in reports) {
      final previous = latestByStore[report.storeId];
      if (previous == null || _isNewer(report, previous)) {
        latestByStore[report.storeId] = report;
      }
    }

    final values = latestByStore.values.map(_priceValue).toList();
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
      return result == 0
          ? a.report.storeId.compareTo(b.report.storeId)
          : result;
    });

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
          final value = _priceValue(report);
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

  ProductPriceValue _priceValue(PriceReport report) {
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
