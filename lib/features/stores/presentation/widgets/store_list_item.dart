import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_ui_components.dart';
import '../../data/models/store_model.dart';
import '../../logic/stores_controller.dart';

class StoreListItem extends StatelessWidget {
  final Store store;
  final StoreSummary summary;
  final VoidCallback onTap;

  const StoreListItem({
    super.key,
    required this.store,
    required this.summary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final summaryLabel = summary.bestPriceCount > 0
        ? 'Best price on ${summary.bestPriceCount} '
              '${summary.bestPriceCount == 1 ? 'item' : 'items'}'
        : summary.latestLoggedAt == null
        ? 'No prices recorded yet'
        : 'Latest price logged ${_formatDate(summary.latestLoggedAt!)}';

    return AppEntityCard(
      emoji: store.displayEmoji,
      title: store.name,
      subtitle: summaryLabel,
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            '${summary.trackedProductCount}',
            style: const TextStyle(
              color: Color(0xFF047857),
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            summary.trackedProductCount == 1 ? 'product' : 'products',
            style: const TextStyle(color: Color(0xFF53645A), fontSize: 12),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}
