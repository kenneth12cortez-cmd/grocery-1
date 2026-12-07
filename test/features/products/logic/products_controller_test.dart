import 'package:flutter_application_1/features/price_reports/data/models/price_report_model.dart';
import 'package:flutter_application_1/features/price_reports/data/price_report_repository.dart';
import 'package:flutter_application_1/features/products/data/products_repository.dart';
import 'package:flutter_application_1/features/products/logic/products_controller.dart';
import 'package:flutter_application_1/features/stores/data/models/product_model.dart';
import 'package:flutter_application_1/features/stores/data/models/store_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('formats products with no remaining price records safely', () async {
    final repository = _FakeProductsRepository(reports: []);
    final product = _product();
    final listController = ProductsController(repository: repository);
    addTearDown(listController.dispose);
    await listController.loadProducts();

    final summary = listController.summaryForProduct(product);
    expect(summary.bestPrice, isNull);
    expect(summary.storeCount, 0);
    expect(summary.hasActivePrices, isFalse);
    expect(summary.priceStatusLabel, 'No active prices logged');
    expect(summary.trackedStoresLabel, 'Tracked at 0 stores');

    final detailsController = ProductDetailsController(
      product: product,
      repository: repository,
    );
    addTearDown(detailsController.dispose);
    await detailsController.loadDetails();

    expect(detailsController.comparisons, isEmpty);
    expect(detailsController.history, isEmpty);
    expect(detailsController.metrics.lowestCurrent, isNull);
    expect(detailsController.metrics.averageUnitPrice, isNull);
    expect(detailsController.metrics.maxSpreadPercent, isNull);
    expect(detailsController.metrics.storeCount, 0);
  });

  test('updates product details through the controller', () async {
    final repository = _FakeProductsRepository();
    final controller = ProductDetailsController(
      product: _product(),
      repository: repository,
    );
    addTearDown(controller.dispose);

    expect(
      await controller.updateProduct(
        name: 'Updated Rice',
        brand: 'New Brand',
        categoryId: 2,
        emoji: '🍚',
      ),
      isTrue,
    );
    expect(controller.product.name, 'Updated Rice');
    expect(controller.product.brand, 'New Brand');
    expect(controller.product.categoryId, 2);
    expect(controller.product.emoji, '🍚');
  });

  test('editing a price entry recalculates pack size and ranking', () async {
    final repository = _FakeProductsRepository();
    final controller = ProductDetailsController(
      product: _product(),
      repository: repository,
    );
    addTearDown(controller.dispose);
    await controller.loadDetails();

    expect(
      await controller.updatePriceEntry(
        entry: controller.history
            .singleWhere((entry) => entry.report.id == 4)
            .report,
        storeId: 3,
        price: 100,
        itemCount: 2,
        sizePerItem: 1,
        measurement: 'kg',
      ),
      isTrue,
    );

    final savedEntry = repository.updatedEntry!;
    expect(savedEntry.totalSize, 2000);
    expect(savedEntry.unitPrice, closeTo(0.05, 0.000001));
    expect(controller.comparisons.first.report.id, 4);
    expect(controller.comparisons.first.calculation.displayUnitPrice, 5);
    expect(controller.metrics.storeCount, 3);
    expect(controller.metrics.averageUnitPrice, closeTo(40, 0.000001));
  });

  test(
    'deleting latest record recalculates ranking and shrinkflation',
    () async {
      final repository = _FakeProductsRepository(
        reports: [
          _report(
            id: 1,
            storeId: 1,
            price: 100,
            date: DateTime(2026, 1),
            sizePerItem: 1000,
          ),
          _report(
            id: 2,
            storeId: 1,
            price: 100,
            date: DateTime(2026, 2),
            sizePerItem: 900,
          ),
          _report(
            id: 3,
            storeId: 2,
            price: 50,
            date: DateTime(2026, 2),
            sizePerItem: 100,
          ),
        ],
      );
      final controller = ProductDetailsController(
        product: _product(),
        repository: repository,
      );
      addTearDown(controller.dispose);
      await controller.loadDetails();
      expect(controller.metrics.storeCount, 2);

      final latestEntry = controller.history.singleWhere(
        (entry) => entry.report.id == 2,
      );
      expect(await controller.deletePriceEntry(latestEntry.report), isTrue);
      expect(
        controller.comparisons
            .singleWhere((entry) => entry.report.storeId == 1)
            .report
            .id,
        1,
      );
      expect(controller.metrics.storeCount, 2);
      expect(controller.history.any((entry) => entry.isShrinkflation), isFalse);

      for (final entry in [...controller.history]) {
        expect(await controller.deletePriceEntry(entry.report), isTrue);
      }
      expect(controller.reports, isEmpty);
      expect(controller.history, isEmpty);
      expect(controller.comparisons, isEmpty);
      expect(controller.metrics.storeCount, 0);
      expect(controller.metrics.averageUnitPrice, isNull);
    },
  );

  test('ranks latest record per store by normalized unit price', () async {
    final repository = _FakeProductsRepository();
    final product = _product();
    final listController = ProductsController(repository: repository);
    addTearDown(listController.dispose);
    await listController.loadProducts();

    final summary = listController.bestPriceForProduct(product);
    expect(summary?.report.id, 4);
    expect(summary?.storeName, 'Best Market');
    expect(summary?.calculation.displayUnitPrice, 50);
    final productSummary = listController.summaryForProduct(product);
    expect(productSummary.storeCount, 3);
    expect(productSummary.savingsVsHighestPercent, closeTo(16.6667, 0.001));
    expect(productSummary.bestPrice?.report.id, 4);

    final detailsController = ProductDetailsController(
      product: product,
      repository: repository,
    );
    addTearDown(detailsController.dispose);
    await detailsController.loadDetails();

    expect(
      detailsController.comparisons.map((comparison) => comparison.report.id),
      [4, 3, 2],
    );
    expect(
      detailsController.comparisons.map((comparison) => comparison.storeName),
      ['Best Market', 'Value Shop', 'Market'],
    );
    expect(detailsController.comparisons.first.isBestValue, isTrue);
    expect(
      detailsController.comparisons[1].moreExpensivePercent,
      closeTo(10, 0.000001),
    );
    expect(
      detailsController.comparisons[2].moreExpensivePercent,
      closeTo(20, 0.000001),
    );
    expect(detailsController.comparisons, hasLength(3));
    expect(detailsController.metrics.storeCount, 3);
    expect(detailsController.metrics.lowestCurrent?.storeName, 'Best Market');
    expect(detailsController.metrics.averageUnitPrice, closeTo(55, 0.000001));
    expect(detailsController.metrics.maxSpreadPercent, closeTo(20, 0.000001));
    expect(detailsController.history.map((entry) => entry.report.id), [
      4,
      3,
      2,
      1,
    ]);
  });

  test(
    'flags shrinkflation only when the latest store record triggers it',
    () async {
      final product = _product();
      final triggeringRepository = _FakeProductsRepository(
        reports: [
          _report(
            id: 1,
            storeId: 1,
            price: 100,
            date: DateTime(2026, 1),
            sizePerItem: 1000,
          ),
          _report(
            id: 2,
            storeId: 1,
            price: 100,
            date: DateTime(2026, 2),
            sizePerItem: 900,
          ),
        ],
      );
      final triggeringController = ProductsController(
        repository: triggeringRepository,
      );
      addTearDown(triggeringController.dispose);
      await triggeringController.loadProducts();
      expect(
        triggeringController.summaryForProduct(product).shrinkflationDetected,
        isTrue,
      );

      final resolvedRepository = _FakeProductsRepository(
        reports: [
          _report(
            id: 1,
            storeId: 1,
            price: 100,
            date: DateTime(2026, 1),
            sizePerItem: 1000,
          ),
          _report(
            id: 2,
            storeId: 1,
            price: 100,
            date: DateTime(2026, 2),
            sizePerItem: 900,
          ),
          _report(
            id: 3,
            storeId: 1,
            price: 120,
            date: DateTime(2026, 3),
            sizePerItem: 1000,
          ),
        ],
      );
      final resolvedController = ProductsController(
        repository: resolvedRepository,
      );
      addTearDown(resolvedController.dispose);
      await resolvedController.loadProducts();
      expect(
        resolvedController.summaryForProduct(product).shrinkflationDetected,
        isFalse,
      );
    },
  );
}

class _FakeProductsRepository extends ProductsRepository {
  _FakeProductsRepository({List<PriceReport>? reports})
    : _reports = reports ?? _defaultReports(),
      super(priceReportRepository: _FakePriceReportRepository());

  final List<PriceReport> _reports;
  PriceReport? updatedEntry;

  @override
  Future<List<Product>> fetchProducts() async => [_product()];

  @override
  Future<List<ProductCategory>> fetchCategories() async => [
    const ProductCategory(id: 1, name: 'Pantry'),
  ];

  @override
  Future<List<Store>> fetchStores() async => [
    _store(1, 'Market'),
    _store(2, 'Value Shop'),
    _store(3, 'Best Market'),
  ];

  @override
  Future<List<PriceReport>> fetchPriceRecords({int? productId}) async {
    final all = _reports;
    return productId == null
        ? [...all]
        : all.where((report) => report.productId == productId).toList();
  }

  @override
  Future<PriceReport> updatePriceEntry(PriceReport entry) async {
    updatedEntry = entry;
    final index = _reports.indexWhere((report) => report.id == entry.id);
    if (index >= 0) _reports[index] = entry;
    return entry;
  }

  @override
  Future<void> deletePriceEntry(int id) async {
    _reports.removeWhere((report) => report.id == id);
  }

  @override
  Future<Product> updateProduct({
    required int productId,
    required String name,
    required String? brand,
    required int? categoryId,
    String? emoji,
  }) async => Product(
    id: productId,
    name: name,
    brand: brand,
    categoryId: categoryId,
    ownerId: 'owner',
    createdAt: DateTime(2026),
    emoji: emoji,
  );
}

List<PriceReport> _defaultReports() => [
  _report(id: 1, storeId: 1, price: 40, date: DateTime(2026, 1)),
  _report(id: 2, storeId: 1, price: 60, date: DateTime(2026, 2)),
  _report(id: 3, storeId: 2, price: 55, date: DateTime(2026, 3)),
  _report(id: 4, storeId: 3, price: 50, date: DateTime(2026, 4)),
];

class _FakePriceReportRepository extends PriceReportRepository {
  _FakePriceReportRepository()
    : super(client: SupabaseClient('http://localhost:54321', 'test-key'));
}

Product _product() => Product(
  id: 7,
  name: 'Rice',
  brand: 'Fresh',
  categoryId: 1,
  ownerId: 'owner',
  createdAt: DateTime(2026),
);

Store _store(int id, String name) =>
    Store(id: id, name: name, ownerId: 'owner', createdAt: DateTime(2026));

PriceReport _report({
  required int id,
  required int storeId,
  required double price,
  required DateTime date,
  double sizePerItem = 100,
}) => PriceReport(
  id: id,
  productId: 7,
  storeId: storeId,
  price: price,
  itemCount: 1,
  sizePerItem: sizePerItem,
  measurement: 'g',
  recordedAt: date,
);
