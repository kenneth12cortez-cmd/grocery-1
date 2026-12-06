import 'package:flutter_application_1/features/price_reports/data/models/price_report_model.dart';
import 'package:flutter_application_1/features/price_reports/data/price_report_repository.dart';
import 'package:flutter_application_1/features/stores/data/models/product_model.dart';
import 'package:flutter_application_1/features/stores/data/models/store_model.dart';
import 'package:flutter_application_1/features/stores/logic/store_products_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test(
    'lists only products with price entries at the selected store',
    () async {
      final repository = _FakePriceReportRepository();
      final controller = StoreProductsController(
        storeId: 3,
        repository: repository,
      );
      addTearDown(controller.dispose);

      await controller.loadProducts();

      expect(repository.requestedStoreId, 3);
      expect(repository.requestedProductIds, [7]);
      expect(controller.products.map((product) => product.id), [7]);
      expect(controller.reportsForProduct(7), hasLength(1));
      expect(controller.comparisonReportsForProduct(7), hasLength(2));
      expect(controller.storeNameForId(4), 'Another Market');
      expect(controller.error, isNull);
    },
  );
}

class _FakePriceReportRepository extends PriceReportRepository {
  _FakePriceReportRepository()
    : super(client: SupabaseClient('http://localhost:54321', 'test-key'));

  int? requestedStoreId;
  List<int>? requestedProductIds;

  @override
  Future<List<ProductCategory>> fetchCategories() async => [
    const ProductCategory(id: 1, name: 'Pantry'),
  ];

  @override
  Future<List<Product>> fetchProducts() async => [
    _product(7, 'Rice'),
    _product(8, 'Tea'),
  ];

  @override
  Future<List<PriceReport>> fetchPriceEntries({
    int? productId,
    List<int>? productIds,
    int? storeId,
  }) async {
    if (storeId != null) requestedStoreId = storeId;
    if (productIds != null) requestedProductIds = productIds;
    final matchingStoreReports = <PriceReport>[
      PriceReport(
        productId: 7,
        storeId: 3,
        price: 42,
        recordedAt: DateTime(2026),
        product: _product(7, 'Rice'),
      ),
    ];
    if (storeId != null) return matchingStoreReports;
    return [
      ...matchingStoreReports,
      PriceReport(
        productId: 7,
        storeId: 4,
        price: 45,
        recordedAt: DateTime(2026),
        product: _product(7, 'Rice'),
        store: Store(
          id: 4,
          name: 'Another Market',
          ownerId: 'owner',
          createdAt: DateTime(2026),
        ),
      ),
    ];
  }

  @override
  Future<List<Store>> fetchStores() async => [
    Store(id: 3, name: 'Market', ownerId: 'owner', createdAt: DateTime(2026)),
    Store(
      id: 4,
      name: 'Another Market',
      ownerId: 'owner',
      createdAt: DateTime(2026),
    ),
  ];
}

Product _product(int id, String name) => Product(
  id: id,
  name: name,
  brand: null,
  category: 'Pantry',
  ownerId: 'owner',
  createdAt: DateTime(2026),
);
