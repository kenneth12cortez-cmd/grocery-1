import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_ui_components.dart';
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
  final List<PriceReport> comparisonReports;
  final String Function(int storeId) storeNameForId;
  final VoidCallback onTap;
  final ValueChanged<PriceReport>? onEditEntry;
  final ValueChanged<PriceReport>? onDeleteEntry;

  const StoreProductCard({
    super.key,
    required this.product,
    required this.categoryName,
    required this.reports,
    this.comparisonReports = const [],
    this.storeNameForId = _defaultStoreName,
    required this.onTap,
    this.onEditEntry,
    this.onDeleteEntry,
  });

  static String _defaultStoreName(int storeId) => 'Store $storeId';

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
    final latestUnitPrice = latestCalculation.displayUnitPrice;
    final previousUnitPrice = previousCalculation.displayUnitPrice;
    if (latestCalculation.baseUnit == previousCalculation.baseUnit &&
        latestUnitPrice != null &&
        previousUnitPrice != null &&
        previousUnitPrice > 0) {
      final change =
          ((latestUnitPrice - previousUnitPrice) / previousUnitPrice) * 100;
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
    final latestUnitPrice = latestCalculation?.displayUnitPrice;
    final brand = product.brand?.trim();
    final priceChangeLabel = _priceChangeLabel();
    return AppEntityCard(
      emoji: product.displayEmoji,
      title: product.name,
      subtitle: [
        if (brand != null && brand.isNotEmpty) brand,
        categoryName,
      ].join(' · '),
      onTap: onTap,
      headerOnlyTap: true,
      padding: const EdgeInsets.all(14),
      trailing: const Icon(Icons.add_circle_outline, color: Color(0xFF059669)),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
                          color: Color(0xFF047857),
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                if (latestUnitPrice != null)
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 120),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text(
                          'Unit price',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${Formatters.currency(latestUnitPrice)}'
                          ' / ${latestCalculation.displayUnitLabel}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                if (onEditEntry != null && onDeleteEntry != null)
                  PopupMenuButton<String>(
                    tooltip: 'Price entry options',
                    onSelected: (value) {
                      if (value == 'edit') {
                        onEditEntry!(latestReport);
                      }
                      if (value == 'delete') {
                        onDeleteEntry!(latestReport);
                      }
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(value: 'edit', child: Text('Edit Entry')),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text('Delete Entry'),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              _packDetails(latestReport, latestCalculation),
              style: const TextStyle(color: Colors.black87, fontSize: 14),
            ),
            if (priceChangeLabel != null) ...[
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerLeft,
                child: AppStatusPill(
                  label: priceChangeLabel,
                  tone: priceChangeLabel.startsWith('Possible shrinkflation')
                      ? AppStatusTone.warning
                      : AppStatusTone.neutral,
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
                style: TextStyle(color: Colors.grey, fontSize: 14),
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
                .map(
                  (report) => PriceReportItem(
                    report: report,
                    onEditEntry: onEditEntry,
                    onDeleteEntry: onDeleteEntry,
                  ),
                ),
          ],
          ..._buildStoreComparisons(),
        ],
      ),
    );
  }

  List<Widget> _buildStoreComparisons() {
    final currentStoreId = reports.isEmpty ? null : reports.first.storeId;
    final otherStoreReports = comparisonReports
        .where((report) => report.storeId != currentStoreId)
        .toList(growable: false);
    if (otherStoreReports.isEmpty) return const [];

    return [
      const Divider(),
      const Text(
        'Latest prices at other stores',
        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
      ),
      ...otherStoreReports.map((report) {
        final calculation = _calculationFor(report);
        final unitPrice = calculation.displayUnitPrice;
        return Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  report.store?.name ?? storeNameForId(report.storeId),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  Formatters.currency(report.price),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                ),
              ),
              if (unitPrice != null) ...[
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    '${Formatters.currency(unitPrice)}'
                    ' / ${calculation.displayUnitLabel}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ),
              ],
            ],
          ),
        );
      }),
    ];
  }
}
