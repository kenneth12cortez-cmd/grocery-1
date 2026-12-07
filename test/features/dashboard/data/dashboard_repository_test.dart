import 'package:flutter_application_1/features/dashboard/data/dashboard_repository.dart';
import 'package:flutter_application_1/features/price_reports/data/models/price_report_model.dart';
import 'package:flutter_application_1/features/price_reports/data/price_report_repository.dart';
import 'package:flutter_application_1/features/products/data/products_repository.dart';
import 'package:flutter_application_1/features/stores/data/models/product_model.dart';
import 'package:flutter_application_1/features/stores/data/models/store_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  final repository = DashboardRepository(
    productsRepository: _UnusedProductsRepository(),
  );

  test('aggregates tracked counts and handles zero price records', () {
    final data = repository.aggregate(
      products: [_product(1, 'Rice'), _product(2, 'Milk')],
      stores: [_store(1, 'Market')],
      priceRecords: const [],
    );

    expect(data.productCount, 2);
    expect(data.storeCount, 1);
    expect(data.priceLogCount, 0);
    expect(data.recentEntries, isEmpty);
    expect(data.topSavings, isEmpty);
    expect(data.shrinkflationProducts, isEmpty);
  });

  test('ranks the top two savings using latest comparable store prices', () {
    final rice = _product(1, 'Rice');
    final milk = _product(2, 'Milk');
    final beans = _product(3, 'Beans');
    final data = repository.aggregate(
      products: [rice, milk, beans],
      stores: [_store(1, 'Market'), _store(2, 'Value Store')],
      priceRecords: [
        _report(id: 1, productId: 1, storeId: 1, price: 99, day: 1),
        _report(id: 2, productId: 1, storeId: 1, price: 10, day: 2),
        _report(id: 3, productId: 1, storeId: 2, price: 40, day: 2),
        _report(id: 4, productId: 2, storeId: 1, price: 5, day: 2),
        _report(id: 5, productId: 2, storeId: 2, price: 30, day: 2),
        _report(id: 6, productId: 3, storeId: 1, price: 10, day: 2),
        _report(id: 7, productId: 3, storeId: 2, price: 20, day: 2),
      ],
    );

    expect(data.topSavings, hasLength(2));
    expect(data.topSavings.map((item) => item.product.name), ['Milk', 'Rice']);
    expect(data.topSavings.first.savingsPercent, closeTo(83.333, 0.01));
    expect(data.topSavings.last.savingsPercent, closeTo(75, 0.001));
    expect(data.topSavings.last.bestStoreName, 'Market');
    expect(data.topSavings.last.unitLabel, '100g');
  });

  test('counts only active latest shrinkflation alerts per product', () {
    final rice = _product(1, 'Rice');
    final milk = _product(2, 'Milk');
    final data = repository.aggregate(
      products: [rice, milk],
      stores: [_store(1, 'Market')],
      priceRecords: [
        _report(id: 1, productId: 1, storeId: 1, price: 100, size: 500, day: 1),
        _report(id: 2, productId: 1, storeId: 1, price: 100, size: 400, day: 2),
        _report(id: 3, productId: 2, storeId: 1, price: 100, size: 500, day: 1),
        _report(id: 4, productId: 2, storeId: 1, price: 100, size: 400, day: 2),
        _report(id: 5, productId: 2, storeId: 1, price: 90, size: 400, day: 3),
      ],
    );

    expect(data.shrinkflationProducts, [rice]);
  });
}

class _UnusedProductsRepository extends ProductsRepository {
  _UnusedProductsRepository()
    : super(
        priceReportRepository: PriceReportRepository(
          client: SupabaseClient('http://localhost:54321', 'test-key'),
        ),
      );
}

Product _product(int id, String name) => Product(
  id: id,
  name: name,
  brand: null,
  categoryId: null,
  ownerId: 'owner',
  createdAt: DateTime(2026, 1, 1),
);

Store _store(int id, String name) => Store(
  id: id,
  name: name,
  ownerId: 'owner',
  createdAt: DateTime(2026, 1, 1),
);

PriceReport _report({
  required int id,
  required int productId,
  required int storeId,
  required double price,
  required int day,
  double size = 100,
}) => PriceReport(
  id: id,
  productId: productId,
  storeId: storeId,
  price: price,
  sizePerItem: size,
  measurement: 'g',
  recordedAt: DateTime(2026, 1, day),
);
