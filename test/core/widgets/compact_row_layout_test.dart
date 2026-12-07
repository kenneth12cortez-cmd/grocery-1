import 'package:flutter_application_1/core/theme/app_theme.dart';
import 'package:flutter_application_1/core/widgets/app_ui_components.dart';
import 'package:flutter_application_1/core/widgets/emoji_picker_field.dart';
import 'package:flutter_application_1/features/dashboard/presentation/widgets/dashboard_header.dart';
import 'package:flutter_application_1/features/dashboard/presentation/widgets/dashboard_store_card.dart';
import 'package:flutter_application_1/features/price_reports/data/models/price_report_model.dart';
import 'package:flutter_application_1/features/profile/presentation/widgets/profile_identity.dart';
import 'package:flutter_application_1/features/stores/data/models/product_model.dart';
import 'package:flutter_application_1/features/stores/data/models/store_model.dart';
import 'package:flutter_application_1/features/stores/logic/stores_controller.dart';
import 'package:flutter_application_1/features/stores/presentation/widgets/store_list_item.dart';
import 'package:flutter_application_1/features/stores/presentation/widgets/store_product_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../compact_viewport.dart';

void main() {
  testWidgets('shared row layouts fit a compact 360x800 viewport', (
    tester,
  ) async {
    useCompactViewport(tester);
    final product = Product(
      id: 1,
      name: 'An exceptionally long product name for small screens',
      brand: 'A very long product brand label',
      categoryId: null,
      ownerId: 'owner',
      createdAt: DateTime(2026),
    );
    final store = Store(
      id: 1,
      name: 'An exceptionally long grocery store name',
      ownerId: 'owner',
      createdAt: DateTime(2026),
    );
    final latest = PriceReport(
      productId: product.id,
      storeId: store.id,
      price: 9999999,
      itemCount: 12,
      sizePerItem: 250,
      measurement: 'g',
      recordedAt: DateTime.utc(2026, 12, 6),
      store: store,
    );
    final otherStore = Store(
      id: 2,
      name: 'Another unusually long grocery store name',
      ownerId: 'owner',
      createdAt: DateTime(2026),
    );
    final comparison = PriceReport(
      productId: product.id,
      storeId: otherStore.id,
      price: 999999,
      itemCount: 12,
      sizePerItem: 250,
      measurement: 'g',
      recordedAt: DateTime.utc(2026, 12, 5),
      store: otherStore,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const DashboardHeader(
                  brandName: 'An exceptionally long application brand',
                  username: 'A very long account name',
                  onProfileTap: _noop,
                ),
                const SizedBox(height: 12),
                AppMetricStrip(
                  metrics: const [
                    AppMetric(label: 'Price entries tracked', value: '999999'),
                    AppMetric(label: 'Store count', value: '888888'),
                    AppMetric(label: 'Product count', value: '777777'),
                  ],
                ),
                const SizedBox(height: 12),
                AppEntityCard(
                  emoji: '🛒',
                  title: product.name,
                  subtitle: product.brand,
                  trailing: const Text(
                    '₱9999999.99 / 100ml',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 12),
                ProfileIdentity(
                  username: 'An exceptionally long shopper username',
                  email: 'a.very.long.email.address@example.invalid',
                  isSaving: false,
                  onEdit: _noop,
                ),
                const SizedBox(height: 12),
                const DashboardStoreCard(
                  title: 'An exceptionally long store card title',
                  description:
                      'A long store description that should wrap without '
                      'pushing the trailing icon out of the card.',
                  onTap: _noop,
                ),
                const SizedBox(height: 12),
                StoreListItem(
                  store: store,
                  summary: const StoreSummary(
                    trackedProductCount: 999,
                    bestPriceCount: 88,
                    latestLoggedAt: null,
                  ),
                  onTap: _noop,
                ),
                const SizedBox(height: 12),
                StoreProductCard(
                  product: product,
                  categoryName: 'An exceptionally long category name',
                  reports: [latest, comparison],
                  comparisonReports: [latest, comparison],
                  storeNameForId: (id) => 'Store with a very long name $id',
                  onTap: _noop,
                  onEditEntry: (_) {},
                  onDeleteEntry: (_) {},
                ),
                const SizedBox(height: 12),
                const EmojiPickerField(
                  value: '🧺',
                  defaultEmoji: '🛒',
                  kind: EmojiPickerKind.product,
                  onChanged: _noopEmoji,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}

void _noop() {}

void _noopEmoji(String? value) {}
