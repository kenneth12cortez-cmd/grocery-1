import 'package:flutter_application_1/features/price_reports/data/models/price_report_model.dart';
import 'package:flutter_application_1/features/products/data/products_repository.dart';
import 'package:flutter_application_1/features/products/presentation/pages/product_details_page.dart';
import 'package:flutter_application_1/features/stores/data/models/product_model.dart';
import 'package:flutter_application_1/features/stores/data/models/store_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../compact_viewport.dart';

void main() {
  testWidgets('shows empty price states and em dashes with zero records', (
    tester,
  ) async {
    useCompactViewport(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: ProductDetailsPage(
          product: Product(
            id: 7,
            name: 'Rice',
            brand: null,
            categoryId: 1,
            ownerId: 'owner',
            createdAt: DateTime(2026),
          ),
          repository: _EmptyProductsRepository(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('No active prices logged'), findsOneWidget);
    expect(
      find.text('No price history recorded for this product.'),
      findsOneWidget,
    );
    expect(find.text('Log Price for This Product'), findsOneWidget);
    expect(find.text('—'), findsNWidgets(3));
  });
}

class _EmptyProductsRepository implements ProductsRepository {
  @override
  Future<List<Product>> fetchProducts() async => [];

  @override
  Future<List<ProductCategory>> fetchCategories() async => [];

  @override
  Future<List<Store>> fetchStores() async => [];

  @override
  Future<List<PriceReport>> fetchPriceRecords({int? productId}) async => [];

  @override
  PriceReport recalculatePriceEntry({
    required PriceReport entry,
    required int storeId,
    required double price,
    required int itemCount,
    required double sizePerItem,
    required String measurement,
  }) => throw UnimplementedError();

  @override
  Future<PriceReport> updatePriceEntry(PriceReport entry) =>
      throw UnimplementedError();

  @override
  Future<void> deletePriceEntry(int id) => throw UnimplementedError();

  @override
  Future<Product> updateProduct({
    required int productId,
    required String name,
    required String? brand,
    required int? categoryId,
    String? emoji,
  }) => throw UnimplementedError();

  @override
  Future<int> countProductPriceRecords(int productId) =>
      throw UnimplementedError();

  @override
  Future<void> deleteProduct(int productId) => throw UnimplementedError();
}
