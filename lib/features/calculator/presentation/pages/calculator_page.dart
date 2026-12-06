import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../data/models/calculation_history_item.dart';
import '../../../price_reports/presentation/pages/add_price_report_page.dart';
import '../../logic/calculator_controller.dart';
import '../widgets/unit_calculator_card.dart';

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  late final CalculatorController controller;

  @override
  void initState() {
    super.initState();
    controller = CalculatorController();
    unawaited(controller.loadHistory());
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) => Scaffold(
        appBar: AppBar(title: const Text('Unit Price Calculator')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Compare package sizes and find the better value while shopping.',
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 20),
            UnitCalculatorCard(
              priceText: controller.priceText,
              itemCountText: controller.itemCountText,
              sizePerItemText: controller.sizePerItemText,
              totalPackMode: controller.totalPackMode,
              measurement: controller.measurement,
              calculation:
                  controller.calculatedResult ?? controller.unitPricePreview,
              onPriceChanged: controller.setPriceText,
              onItemCountChanged: controller.setItemCountText,
              onSizePerItemChanged: controller.setSizePerItemText,
              onTotalPackModeChanged: controller.setTotalPackMode,
              onMeasurementChanged: controller.setMeasurement,
              calculatorMode: true,
              isCalculated: controller.calculatedResult != null,
              labelText: controller.labelText,
              inputRevision: controller.inputRevision,
              priceError: controller.priceError,
              itemCountError: controller.itemCountError,
              sizeError: controller.sizeError,
              onCalculate: controller.calculate,
              onClear: controller.clear,
              onLabelChanged: controller.setLabelText,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: controller.canSave
                  ? () => _saveCurrent(context)
                  : null,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Save as Price Entry'),
            ),
            const SizedBox(height: 28),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Recent Calculations',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                if (controller.history.isNotEmpty)
                  TextButton(
                    onPressed: controller.clearHistory,
                    child: const Text('Clear History'),
                  ),
              ],
            ),
            if (controller.historyError != null) ...[
              const SizedBox(height: 4),
              Text(
                controller.historyError!,
                style: const TextStyle(color: Colors.red),
              ),
            ],
            if (controller.history.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'Your completed calculations will appear here.',
                  style: TextStyle(color: Colors.black54),
                ),
              )
            else
              ..._historyCards(),
          ],
        ),
      ),
    );
  }

  List<Widget> _historyCards() {
    final grouped = <String, List<CalculationHistoryItem>>{};
    for (final item in controller.history) {
      if (item.baseUnit.isNotEmpty) {
        grouped.putIfAbsent(item.baseUnit, () => []).add(item);
      }
    }
    final bestItems = <CalculationHistoryItem>{};
    for (final items in grouped.values) {
      if (items.length < 2) continue;
      var best = items.first;
      for (final item in items.skip(1)) {
        if (item.normalizedUnitPrice < best.normalizedUnitPrice) best = item;
      }
      bestItems.add(best);
    }

    return controller.history
        .map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _CalculationHistoryCard(
              item: item,
              index: controller.history.indexOf(item),
              isBestValue: bestItems.contains(item),
              onTap: () => controller.loadCalculation(item),
              onSave: () => _saveHistoryItem(context, item),
            ),
          ),
        )
        .toList(growable: false);
  }

  void _saveCurrent(BuildContext context) {
    if (!controller.canSave) return;
    _openPriceEntry(
      context,
      price: controller.priceText,
      itemCount: controller.itemCountText,
      sizePerItem: controller.sizePerItemText,
      totalPackMode: controller.totalPackMode,
      measurement: controller.measurement,
      label: controller.labelText,
    );
  }

  void _saveHistoryItem(BuildContext context, CalculationHistoryItem item) {
    _openPriceEntry(
      context,
      price: item.price.toString(),
      itemCount: item.packCount.toString(),
      sizePerItem: item.sizePerPack.toString(),
      totalPackMode: item.totalPackMode,
      measurement: item.unit,
      label: item.label,
    );
  }

  void _openPriceEntry(
    BuildContext context, {
    required String price,
    required String itemCount,
    required String sizePerItem,
    required bool totalPackMode,
    required String measurement,
    required String label,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddPriceReportPage(
          price: price,
          itemCount: itemCount,
          sizePerItem: sizePerItem,
          totalPackMode: totalPackMode,
          measurement: measurement,
          brand: label.trim().isEmpty ? null : label.trim(),
        ),
      ),
    );
  }
}

class _CalculationHistoryCard extends StatelessWidget {
  final CalculationHistoryItem item;
  final int index;
  final bool isBestValue;
  final VoidCallback onTap;
  final VoidCallback onSave;

  const _CalculationHistoryCard({
    required this.item,
    required this.index,
    required this.isBestValue,
    required this.onTap,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final title = item.label.trim().isEmpty ? 'Item #${index + 1}' : item.label;
    final totalLabel = item.baseUnit == 'pcs' ? 'pc' : item.baseUnit;

    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        if (isBestValue) ...[
                          const SizedBox(width: 8),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: const Color(0xFFE5F5E9),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              child: Text(
                                'BEST VALUE',
                                style: TextStyle(
                                  color: Color(0xFF23783A),
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      item.totalPackMode
                          ? '${item.packCount} pcs • ${_number(item.sizePerPack)}${item.unit} total = ${_number(item.totalBaseSize)}$totalLabel  •  ₱${item.price.toStringAsFixed(2)}'
                          : '${item.packCount} × ${_number(item.sizePerPack)}${item.unit} = ${_number(item.totalBaseSize)}$totalLabel  •  ₱${item.price.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 12,
                      ),
                    ),
                    if (item.packCount > 1) ...[
                      const SizedBox(height: 4),
                      Text(
                        '₱${(item.price / item.packCount).toStringAsFixed(2)} / pc • ${_number(_sizePerItem(item))}${item.unit} / pc',
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 12,
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      '₱${item.normalizedUnitPrice.toStringAsFixed(2)} / ${item.normalizedUnitLabel}',
                      style: const TextStyle(
                        color: Color(0xFF23783A),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Save as Price Entry',
                onPressed: onSave,
                icon: const Icon(Icons.save_outlined),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _number(double value) =>
      value == value.roundToDouble() ? value.toInt().toString() : '$value';

  static double _sizePerItem(CalculationHistoryItem item) =>
      item.totalPackMode && item.packCount > 0
      ? item.sizePerPack / item.packCount
      : item.sizePerPack;
}
