import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_application_1/features/price_reports/data/models/price_report_model.dart';
import 'package:flutter_application_1/features/stores/data/models/product_model.dart';
import 'package:flutter_application_1/features/stores/presentation/widgets/store_product_card.dart';

import '../../../compact_viewport.dart';

void main() {
  final product = Product(
    id: 7,
    name: 'Coffee',
    brand: 'Fresh',
    categoryId: 2,
    ownerId: 'owner-1',
    createdAt: DateTime(2026),
  );

  testWidgets('shows latest shelf, pack, and normalized unit price', (
    tester,
  ) async {
    useCompactViewport(tester);
    final latest = PriceReport(
      id: 2,
      productId: product.id,
      storeId: 3,
      price: 85,
      itemCount: 2,
      sizePerItem: 250,
      measurement: 'g',
      recordedAt: DateTime.utc(2026, 12, 6),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StoreProductCard(
            product: product,
            categoryName: 'Drinks',
            reports: [latest],
            onTap: () {},
          ),
        ),
      ),
    );

    expect(find.text('Coffee'), findsOneWidget);
    expect(find.text('Fresh · Drinks'), findsOneWidget);
    expect(find.text('₱85.00'), findsOneWidget);
    expect(find.text('2 × 250g = 500g'), findsOneWidget);
    expect(find.text('₱17.00 / 100g'), findsOneWidget);
  });

  testWidgets('shows shrinkflation context for historical price records', (
    tester,
  ) async {
    useCompactViewport(tester);
    final previous = PriceReport(
      id: 1,
      productId: product.id,
      storeId: 3,
      price: 85,
      itemCount: 2,
      sizePerItem: 250,
      measurement: 'g',
      recordedAt: DateTime.utc(2026, 11, 6),
    );
    final latest = PriceReport(
      id: 2,
      productId: product.id,
      storeId: 3,
      price: 85,
      itemCount: 2,
      sizePerItem: 200,
      measurement: 'g',
      recordedAt: DateTime.utc(2026, 12, 6),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StoreProductCard(
            product: product,
            categoryName: 'Drinks',
            reports: [latest, previous],
            onTap: () {},
          ),
        ),
      ),
    );

    expect(find.textContaining('Possible shrinkflation'), findsOneWidget);
  });

  testWidgets('compares latest prices for the same product across stores', (
    tester,
  ) async {
    useCompactViewport(tester);
    final currentStoreReport = PriceReport(
      productId: product.id,
      storeId: 3,
      price: 85,
      itemCount: 2,
      sizePerItem: 250,
      measurement: 'g',
      recordedAt: DateTime.utc(2026, 12, 6),
    );
    final otherStoreReport = PriceReport(
      productId: product.id,
      storeId: 4,
      price: 90,
      itemCount: 2,
      sizePerItem: 250,
      measurement: 'g',
      recordedAt: DateTime.utc(2026, 12, 6),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StoreProductCard(
            product: product,
            categoryName: 'Drinks',
            reports: [currentStoreReport],
            comparisonReports: [currentStoreReport, otherStoreReport],
            storeNameForId: (id) => id == 4 ? 'Another Market' : 'Market',
            onTap: () {},
          ),
        ),
      ),
    );

    expect(find.text('Latest prices at other stores'), findsOneWidget);
    expect(find.text('Another Market'), findsOneWidget);
    expect(find.text('₱18.00 / 100g'), findsOneWidget);
  });
}
