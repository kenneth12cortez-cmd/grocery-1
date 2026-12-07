import '../../../core/utils/shrinkflation_helper.dart';
import '../../../core/utils/unit_converter.dart';
import '../../price_reports/data/models/price_report_model.dart';
import '../../products/data/products_repository.dart';
import '../../stores/data/models/product_model.dart';
import '../../stores/data/models/store_model.dart';

class DashboardPriceEntry {
  final PriceReport report;
  final Product product;
  final String storeName;
  final UnitCalculationResult calculation;
  final String packBreakdown;

  const DashboardPriceEntry({
    required this.report,
    required this.product,
    required this.storeName,
    required this.calculation,
    required this.packBreakdown,
  });
}

class DashboardSavings {
  final Product product;
  final String bestStoreName;
  final double bestUnitPrice;
  final String unitLabel;
  final double savingsPercent;

  const DashboardSavings({
    required this.product,
    required this.bestStoreName,
    required this.bestUnitPrice,
    required this.unitLabel,
    required this.savingsPercent,
  });
}

class DashboardData {
  final int productCount;
  final int storeCount;
  final int priceLogCount;
  final List<Product> shrinkflationProducts;
  final List<DashboardSavings> topSavings;
  final List<DashboardPriceEntry> recentEntries;

  const DashboardData({
    required this.productCount,
    required this.storeCount,
    required this.priceLogCount,
    required this.shrinkflationProducts,
    required this.topSavings,
    required this.recentEntries,
  });
}

abstract class DashboardDataRepository {
  Future<DashboardData> fetchDashboardData();
}

class DashboardRepository implements DashboardDataRepository {
  final ProductsRepository _productsRepository;
  final UnitConverter _unitConverter;
  final ShrinkflationHelper _shrinkflationHelper;

  DashboardRepository({
    ProductsRepository? productsRepository,
    this._unitConverter = const UnitConverter(),
    this._shrinkflationHelper = const ShrinkflationHelper(),
  }) : _productsRepository = productsRepository ?? ProductsRepository();

  @override
  Future<DashboardData> fetchDashboardData() async {
    final products = await _productsRepository.fetchProducts();
    final stores = await _productsRepository.fetchStores();
    final priceRecords = await _productsRepository.fetchPriceRecords();

    return aggregate(
      products: products,
      stores: stores,
      priceRecords: priceRecords,
    );
  }

  DashboardData aggregate({
    required List<Product> products,
    required List<Store> stores,
    required List<PriceReport> priceRecords,
  }) {
    final productsById = {for (final product in products) product.id: product};
    final storesById = {for (final store in stores) store.id: store};
    final validStoreIds = storesById.keys.toSet();
    final recordsByProduct = <int, List<PriceReport>>{};
    for (final record in priceRecords) {
      recordsByProduct.putIfAbsent(record.productId, () => []).add(record);
    }

    final shrinkflationProducts = <Product>[];
    for (final product in products) {
      final byStore = <int, List<PriceReport>>{};
      for (final record in recordsByProduct[product.id] ?? const []) {
        if (validStoreIds.contains(record.storeId)) {
          byStore.putIfAbsent(record.storeId, () => []).add(record);
        }
      }

      final hasLatestAlert = byStore.values.any((storeRecords) {
        final latest = _latestByStore(storeRecords);
        final chronological = [...storeRecords]..sort(_compareRecords);
        return _shrinkflationHelper
            .detectAllShrinkflationEvents(chronological)
            .any((alert) => identical(alert.current, latest));
      });
      if (hasLatestAlert) shrinkflationProducts.add(product);
    }

    final savings = <DashboardSavings>[];
    for (final product in products) {
      final reports = (recordsByProduct[product.id] ?? const [])
          .where((record) => validStoreIds.contains(record.storeId))
          .toList(growable: false);
      final latestByStore = <int, PriceReport>{};
      for (final record in reports) {
        final previous = latestByStore[record.storeId];
        if (previous == null || _isNewer(record, previous)) {
          latestByStore[record.storeId] = record;
        }
      }

      final values = latestByStore.values
          .map(
            (report) =>
                _buildPriceEntry(report, product, storesById[report.storeId]),
          )
          .where(
            (entry) =>
                entry.calculation.displayUnitPrice != null &&
                entry.calculation.displayUnitPrice! > 0,
          )
          .toList(growable: false);
      if (values.length < 2) continue;

      values.sort((a, b) {
        final priceCompare = a.calculation.displayUnitPrice!.compareTo(
          b.calculation.displayUnitPrice!,
        );
        return priceCompare != 0
            ? priceCompare
            : a.report.storeId.compareTo(b.report.storeId);
      });
      final unitLabel = values.first.calculation.displayUnitLabel;
      final comparable = values
          .where((entry) => entry.calculation.displayUnitLabel == unitLabel)
          .toList(growable: false);
      if (comparable.length < 2) continue;
      comparable.sort(
        (a, b) => a.calculation.displayUnitPrice!.compareTo(
          b.calculation.displayUnitPrice!,
        ),
      );
      final best = comparable.first;
      final highestPrice = comparable.last.calculation.displayUnitPrice!;
      if (highestPrice <= 0) continue;
      savings.add(
        DashboardSavings(
          product: product,
          bestStoreName: best.storeName,
          bestUnitPrice: best.calculation.displayUnitPrice!,
          unitLabel: unitLabel,
          savingsPercent:
              ((highestPrice - best.calculation.displayUnitPrice!) /
                  highestPrice) *
              100,
        ),
      );
    }
    savings.sort((a, b) {
      final percentCompare = b.savingsPercent.compareTo(a.savingsPercent);
      return percentCompare != 0
          ? percentCompare
          : a.product.name.compareTo(b.product.name);
    });

    final recentRecords = [...priceRecords]
      ..sort((a, b) => _compareRecords(b, a));
    final recentEntries = <DashboardPriceEntry>[];
    for (final record in recentRecords.take(3)) {
      final product =
          productsById[record.productId] ??
          record.product ??
          Product(
            id: record.productId,
            name: record.name ?? 'Product ${record.productId}',
            brand: record.brand,
            categoryId: null,
            ownerId: record.ownerId,
            createdAt: record.createdAt ?? record.recordedAt,
          );
      recentEntries.add(
        _buildPriceEntry(record, product, storesById[record.storeId]),
      );
    }

    return DashboardData(
      productCount: products.length,
      storeCount: stores.length,
      priceLogCount: priceRecords.length,
      shrinkflationProducts: List.unmodifiable(shrinkflationProducts),
      topSavings: List.unmodifiable(savings.take(2)),
      recentEntries: List.unmodifiable(recentEntries),
    );
  }

  DashboardPriceEntry _buildPriceEntry(
    PriceReport report,
    Product product,
    Store? store,
  ) {
    final calculation = _unitConverter.calculate(
      price: report.price,
      itemCount: report.itemCount,
      sizePerItem: report.sizePerItem,
      unit: report.measurement,
    );
    return DashboardPriceEntry(
      report: report,
      product: product,
      storeName: store?.name ?? report.store?.name ?? 'Store ${report.storeId}',
      calculation: calculation,
      packBreakdown: _packBreakdown(report, calculation),
    );
  }

  PriceReport _latestByStore(List<PriceReport> reports) {
    var latest = reports.first;
    for (final report in reports.skip(1)) {
      if (_isNewer(report, latest)) latest = report;
    }
    return latest;
  }

  bool _isNewer(PriceReport candidate, PriceReport previous) {
    final comparison = _compareRecords(candidate, previous);
    return comparison > 0;
  }

  int _compareRecords(PriceReport a, PriceReport b) {
    final recorded = a.recordedAt.compareTo(b.recordedAt);
    if (recorded != 0) return recorded;
    final created = (a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0))
        .compareTo(b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0));
    if (created != 0) return created;
    return (a.id ?? 0).compareTo(b.id ?? 0);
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
}
