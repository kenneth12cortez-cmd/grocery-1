import 'package:flutter_application_1/features/price_reports/data/models/price_report_model.dart';
import 'package:flutter_application_1/features/price_reports/data/price_report_repository.dart';
import 'package:flutter_application_1/features/stores/data/models/product_model.dart';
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
      expect(controller.products.map((product) => product.id), [7]);
      expect(controller.reportsForProduct(7), hasLength(1));
      expect(controller.error, isNull);
    },
  );
}

class _FakePriceReportRepository extends PriceReportRepository {
  _FakePriceReportRepository()
    : super(client: SupabaseClient('http://localhost:54321', 'test-key'));

  int? requestedStoreId;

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
    int? storeId,
  }) async {
    requestedStoreId = storeId;
    return [
      PriceReport(
        productId: 7,
        storeId: storeId,
        price: 42,
        recordedAt: DateTime(2026),
      ),
    ];
  }
}

Product _product(int id, String name) => Product(
  id: id,
  name: name,
  brand: null,
  categoryId: 1,
  storeId: null,
  ownerId: 'owner',
  createdAt: DateTime(2026),
);
