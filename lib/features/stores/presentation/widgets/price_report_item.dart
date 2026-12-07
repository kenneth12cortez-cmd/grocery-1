import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/formatters.dart';
import '../../../price_reports/data/models/price_report_model.dart';

class PriceReportItem extends StatelessWidget {
  final PriceReport report;
  final ValueChanged<PriceReport>? onEditEntry;
  final ValueChanged<PriceReport>? onDeleteEntry;

  const PriceReportItem({
    super.key,
    required this.report,
    this.onEditEntry,
    this.onDeleteEntry,
  });

  @override
  Widget build(BuildContext context) {
    final notes = report.notes?.trim();
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F8F3),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  Formatters.currency(report.price),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF38A653),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Flexible(
                child: Text(
                  report.date,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ),
              if (onEditEntry != null && onDeleteEntry != null)
                PopupMenuButton<String>(
                  tooltip: 'Price entry options',
                  onSelected: (value) {
                    if (value == 'edit') onEditEntry!(report);
                    if (value == 'delete') onDeleteEntry!(report);
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'edit', child: Text('Edit Entry')),
                    PopupMenuItem(value: 'delete', child: Text('Delete Entry')),
                  ],
                ),
            ],
          ),
          if (notes != null && notes.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(notes, style: const TextStyle(fontSize: 14)),
          ],
        ],
      ),
    );
  }
}
