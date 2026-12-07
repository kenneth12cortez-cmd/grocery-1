import 'package:flutter_application_1/features/price_reports/data/price_report_repository.dart';
import 'package:flutter_application_1/features/price_reports/logic/add_price_report_controller.dart';
import 'package:flutter_application_1/features/price_reports/presentation/pages/add_price_report_page.dart';
import 'package:flutter_application_1/features/stores/data/models/product_model.dart';
import 'package:flutter_application_1/features/stores/data/models/store_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../compact_viewport.dart';

void main() {
  testWidgets('renders null-emoji product and store rows and opens picker', (
    tester,
  ) async {
    useCompactViewport(tester);
    final controller = _controller();
    controller.products.add(
      Product(
        id: 1,
        name: 'Rice',
        brand: null,
        categoryId: null,
        ownerId: 'owner',
        createdAt: DateTime(2026),
      ),
    );
    controller.stores.add(
      Store(id: 2, name: 'Market', ownerId: 'owner', createdAt: DateTime(2026)),
    );
    await tester.pumpWidget(
      MaterialApp(home: AddPriceReportPage(controller: controller)),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('product-1-null')));
    await tester.pumpAndSettle();
    expect(find.text('🛒'), findsNWidgets(2));
    expect(find.text('Rice'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Enter a new product').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Change icon'));
    await tester.tap(find.text('Change icon'));
    await tester.pumpAndSettle();
    expect(find.text('Choose an icon'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('🥛'));
    await tester.pumpAndSettle();
    expect(find.text('🥛'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final storeDropdown = find.byKey(const ValueKey('store-1-null'));
    await tester.ensureVisible(storeDropdown);
    await tester.tap(storeDropdown);
    await tester.pumpAndSettle();
    expect(find.text('🏪'), findsOneWidget);
    expect(find.text('Market'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders cleanly with empty product and store lists', (
    tester,
  ) async {
    final controller = _controller();
    await tester.pumpWidget(
      MaterialApp(home: AddPriceReportPage(controller: controller)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Enter a new product'), findsOneWidget);
    expect(find.text('No product categories are available.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

AddPriceReportController _controller() => AddPriceReportController(
  repository: PriceReportRepository(
    client: SupabaseClient(
      'http://localhost:54321',
      'test-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
    ),
  ),
);
