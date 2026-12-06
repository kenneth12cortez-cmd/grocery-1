import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/shrinkflation_helper.dart';
import '../../../../core/utils/unit_converter.dart';
import '../../../price_reports/data/models/price_report_model.dart';
import '../../data/models/product_model.dart';
import 'price_report_item.dart';

class StoreProductCard extends StatelessWidget {
  final Product product;
  final String categoryName;
  final List<PriceReport> reports;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  const StoreProductCard({
    super.key,
    required this.product,
    required this.categoryName,
    required this.reports,
    required this.onTap,
    this.onDelete,
  });

  PriceReport? get _latestReport => reports.isEmpty ? null : reports.first;

  UnitCalculationResult _calculationFor(PriceReport report) {
    return const UnitConverter().calculate(
      price: report.price,
      itemCount: report.itemCount,
      sizePerItem: report.sizePerItem,
      unit: report.measurement,
    );
  }

  String _formatSize(double size) {
    final formatted = size.toStringAsFixed(2);
    return formatted
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  String _packDetails(PriceReport report, UnitCalculationResult calculation) {
    final baseUnit = calculation.baseUnit;
    if (baseUnit.isEmpty) {
      return '${report.itemCount} × ${_formatSize(report.sizePerItem)}'
          '${report.measurement}';
    }
    if (report.itemCount <= 1) {
      return '${_formatSize(calculation.totalBaseSize)}$baseUnit';
    }
    return '${report.itemCount} × ${_formatSize(report.sizePerItem)}'
        '${report.measurement} = '
        '${_formatSize(calculation.totalBaseSize)}$baseUnit';
  }

  String? _priceChangeLabel() {
    if (reports.length < 2) return null;

    final shrinkflation = const ShrinkflationHelper().detectLatestShrinkflation(
      reports,
    );
    if (shrinkflation != null) {
      return 'Possible shrinkflation · unit price up '
          '${shrinkflation.unitPriceIncreasePercent.toStringAsFixed(1)}%';
    }

    final latest = reports[0];
    final previous = reports[1];
    final latestCalculation = _calculationFor(latest);
    final previousCalculation = _calculationFor(previous);
    if (latestCalculation.baseUnit == previousCalculation.baseUnit &&
        latestCalculation.displayUnitPrice != null &&
        previousCalculation.displayUnitPrice != null &&
        previousCalculation.displayUnitPrice! > 0) {
      final change =
          ((latestCalculation.displayUnitPrice! -
                  previousCalculation.displayUnitPrice!) /
              previousCalculation.displayUnitPrice!) *
          100;
      if (change.abs() < 0.05) return null;
      return 'Unit price ${change > 0 ? 'up' : 'down'} '
          '${change.abs().toStringAsFixed(1)}%';
    }

    final priceChange = latest.price - previous.price;
    if (priceChange.abs() < 0.005) return null;
    return 'Price ${priceChange > 0 ? 'up' : 'down'} '
        '${Formatters.currency(priceChange.abs())}';
  }

  @override
  Widget build(BuildContext context) {
    final latestReport = _latestReport;
    final latestCalculation = latestReport == null
        ? null
        : _calculationFor(latestReport);
    final priceChangeLabel = _priceChangeLabel();
    return Card(
      color: Colors.white,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFE8E8E8)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFE8F6EB),
                child: Icon(Icons.shopping_basket, color: Color(0xFF38A653)),
              ),
              title: Text(
                product.name,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                [
                  if (product.brand?.trim().isNotEmpty ?? false)
                    product.brand!.trim(),
                  categoryName,
                ].join(' · '),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.add_circle_outline,
                    color: Color(0xFF58B86B),
                  ),
                  IconButton(
                    tooltip: onDelete == null
                        ? 'Cannot delete a product with price reports'
                        : 'Delete product',
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: onDelete,
                  ),
                ],
              ),
              onTap: onTap,
            ),
            if (latestReport != null && latestCalculation != null) ...[
              const Divider(),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Latest shelf price',
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          Formatters.currency(latestReport.price),
                          style: const TextStyle(
                            color: Color(0xFF38A653),
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (latestCalculation.displayUnitPrice != null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text(
                          'Unit price',
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${Formatters.currency(latestCalculation.displayUnitPrice!)}'
                          ' / ${latestCalculation.displayUnitLabel}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                _packDetails(latestReport, latestCalculation),
                style: const TextStyle(color: Colors.black87, fontSize: 13),
              ),
              if (priceChangeLabel != null) ...[
                const SizedBox(height: 6),
                Text(
                  priceChangeLabel,
                  style: const TextStyle(
                    color: Color(0xFF7A6B45),
                    fontSize: 12,
                  ),
                ),
              ],
            ],
            if (reports.isEmpty) ...[
              const Divider(),
              const Padding(
                padding: EdgeInsets.only(top: 8, bottom: 4),
                child: Text(
                  'No prices reported yet.',
                  style: TextStyle(color: Colors.grey, fontSize: 13),
                ),
              ),
            ] else if (reports.length > 1) ...[
              const Divider(),
              const Text(
                'Previous reports',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              ...reports
                  .skip(1)
                  .map((report) => PriceReportItem(report: report)),
            ],
          ],
        ),
      ),
    );
  }
}
