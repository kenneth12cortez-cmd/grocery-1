import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/unit_converter.dart';

class UnitCalculatorCard extends StatelessWidget {
  final String priceText;
  final String itemCountText;
  final String sizePerItemText;
  final String measurement;
  final UnitCalculationResult calculation;
  final ValueChanged<String> onPriceChanged;
  final ValueChanged<String> onItemCountChanged;
  final ValueChanged<String> onSizePerItemChanged;
  final ValueChanged<String> onMeasurementChanged;

  const UnitCalculatorCard({
    super.key,
    required this.priceText,
    required this.itemCountText,
    required this.sizePerItemText,
    required this.measurement,
    required this.calculation,
    required this.onPriceChanged,
    required this.onItemCountChanged,
    required this.onSizePerItemChanged,
    required this.onMeasurementChanged,
  });

  @override
  Widget build(BuildContext context) {
    final unitPrice = calculation.pricePerBaseUnit;
    final displayPrice = calculation.displayUnitPrice;
    final displayLabel = calculation.displayUnitLabel;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Unit price calculator',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: priceText,
              onChanged: onPriceChanged,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Price',
                prefixText: '₱ ',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: itemCountText,
                    onChanged: onItemCountChanged,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Pack count',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    initialValue: sizePerItemText,
                    onChanged: onSizePerItemChanged,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Size per pack',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: measurement,
              decoration: const InputDecoration(
                labelText: 'Unit',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'g', child: Text('g')),
                DropdownMenuItem(value: 'kg', child: Text('kg')),
                DropdownMenuItem(value: 'ml', child: Text('ml')),
                DropdownMenuItem(value: 'L', child: Text('L')),
                DropdownMenuItem(value: 'pcs', child: Text('pcs')),
              ],
              onChanged: (value) {
                if (value != null) onMeasurementChanged(value);
              },
            ),
            const SizedBox(height: 16),
            DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFFF2F8F3),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Base unit price: ₱${unitPrice.toStringAsFixed(4)} / ${calculation.baseUnit.isEmpty ? 'unit' : calculation.baseUnit}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      displayPrice == null
                          ? 'Standardized unit price unavailable'
                          : '₱${displayPrice.toStringAsFixed(2)} / $displayLabel',
                      style: const TextStyle(
                        color: Color(0xFF388A4A),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
