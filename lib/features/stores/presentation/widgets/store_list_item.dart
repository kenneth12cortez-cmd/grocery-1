import 'package:material_ui/material_ui.dart';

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
    final details = [store.branch, store.location]
        .whereType<String>()
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toSet()
        .join(' · ');
    final summaryLabel = summary.bestPriceCount > 0
        ? 'Best price on ${summary.bestPriceCount} '
              '${summary.bestPriceCount == 1 ? 'item' : 'items'}'
        : summary.latestLoggedAt == null
        ? 'No prices recorded yet'
        : 'Latest price logged ${_formatDate(summary.latestLoggedAt!)}';

    return Card(
      color: Colors.white,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFE8E8E8)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const CircleAvatar(
                backgroundColor: Color(0xFFE8F6EB),
                child: Icon(Icons.store_outlined, color: Color(0xFF38A653)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      store.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (details.isNotEmpty)
                      Text(
                        details,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 13,
                        ),
                      ),
                    const SizedBox(height: 8),
                    Text(
                      '${summary.trackedProductCount} '
                      '${summary.trackedProductCount == 1 ? 'product' : 'products'} '
                      'tracked · $summaryLabel',
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}
