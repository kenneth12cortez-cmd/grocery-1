import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_ui_components.dart';

class ProfileActivitySection extends StatelessWidget {
  final int? productCount;
  final int? storeCount;
  final int? priceEntryCount;

  const ProfileActivitySection({
    super.key,
    required this.productCount,
    required this.storeCount,
    required this.priceEntryCount,
  });

  @override
  Widget build(BuildContext context) {
    return AppMetricStrip(
      metrics: [
        AppMetric(
          label: 'Products',
          value: productCount?.toString() ?? '—',
          icon: Icons.shopping_basket_outlined,
        ),
        AppMetric(
          label: 'Stores',
          value: storeCount?.toString() ?? '—',
          icon: Icons.store_outlined,
        ),
        AppMetric(
          label: 'Price Entries',
          value: priceEntryCount?.toString() ?? '—',
          icon: Icons.receipt_long_outlined,
        ),
      ],
    );
  }
}
