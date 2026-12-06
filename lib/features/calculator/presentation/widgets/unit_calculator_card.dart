import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/unit_converter.dart';

class UnitCalculatorCard extends StatelessWidget {
  final String priceText;
  final String itemCountText;
  final String sizePerItemText;
  final bool totalPackMode;
  final String measurement;
  final UnitCalculationResult calculation;
  final ValueChanged<String> onPriceChanged;
  final ValueChanged<String> onItemCountChanged;
  final ValueChanged<String> onSizePerItemChanged;
  final ValueChanged<bool> onTotalPackModeChanged;
  final ValueChanged<String> onMeasurementChanged;
  final bool calculatorMode;
  final bool isCalculated;
  final String labelText;
  final int inputRevision;
  final String? priceError;
  final String? itemCountError;
  final String? sizeError;
  final VoidCallback? onCalculate;
  final VoidCallback? onClear;
  final ValueChanged<String>? onLabelChanged;

  const UnitCalculatorCard({
    super.key,
    required this.priceText,
    required this.itemCountText,
    required this.sizePerItemText,
    this.totalPackMode = false,
    required this.measurement,
    required this.calculation,
    required this.onPriceChanged,
    required this.onItemCountChanged,
    required this.onSizePerItemChanged,
    required this.onTotalPackModeChanged,
    required this.onMeasurementChanged,
    this.calculatorMode = false,
    this.isCalculated = true,
    this.labelText = '',
    this.inputRevision = 0,
    this.priceError,
    this.itemCountError,
    this.sizeError,
    this.onCalculate,
    this.onClear,
    this.onLabelChanged,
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
          children: calculatorMode
              ? _buildCalculatorMode(
                  unitPrice: unitPrice,
                  displayPrice: displayPrice,
                  displayLabel: displayLabel,
                )
              : _buildPriceEntryMode(
                  unitPrice: unitPrice,
                  displayPrice: displayPrice,
                  displayLabel: displayLabel,
                ),
        ),
      ),
    );
  }

  List<Widget> _buildCalculatorMode({
    required double unitPrice,
    required double? displayPrice,
    required String displayLabel,
  }) {
    final visibleResult = isCalculated && displayPrice != null;

    return [
      DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFF172321),
          borderRadius: BorderRadius.circular(12),
        ),
        child: SizedBox(
          width: double.infinity,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  visibleResult
                      ? '₱${displayPrice.toStringAsFixed(2)} / $displayLabel'
                      : '— / ${measurement == 'g' ||
                                measurement == 'kg' ||
                                measurement == 'oz' ||
                                measurement == 'lb'
                            ? '100g'
                            : measurement == 'ml' ||
                                  measurement == 'L' ||
                                  measurement == 'fl oz'
                            ? '100ml'
                            : 'unit'}',
                  style: const TextStyle(
                    color: Color(0xFFF1FAF3),
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  visibleResult
                      ? _calculatorSubtitle(unitPrice)
                      : 'Enter details & tap Calculate',
                  style: const TextStyle(
                    color: Color(0xFFB9CBC4),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      const SizedBox(height: 16),
      SegmentedButton<bool>(
        segments: const [
          ButtonSegment(value: false, label: Text('Per pack')),
          ButtonSegment(value: true, label: Text('Total pack')),
        ],
        selected: {totalPackMode},
        onSelectionChanged: (selection) =>
            onTotalPackModeChanged(selection.first),
      ),
      const SizedBox(height: 12),
      TextFormField(
        key: ValueKey('calculator-price-$inputRevision'),
        initialValue: priceText,
        onChanged: onPriceChanged,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: 'Price',
          prefixText: '₱ ',
          border: const OutlineInputBorder(),
          errorText: priceError,
        ),
      ),
      const SizedBox(height: 12),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: TextFormField(
              key: ValueKey('calculator-count-$inputRevision'),
              initialValue: itemCountText,
              enabled: !totalPackMode,
              onChanged: onItemCountChanged,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Pack count',
                border: const OutlineInputBorder(),
                errorText: itemCountError,
                filled: totalPackMode,
                fillColor: totalPackMode ? const Color(0xFFF2F4F3) : null,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextFormField(
              key: ValueKey('calculator-size-$inputRevision'),
              initialValue: sizePerItemText,
              onChanged: onSizePerItemChanged,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: totalPackMode ? 'Total size' : 'Size per pack',
                border: const OutlineInputBorder(),
                errorText: sizeError,
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      DropdownButtonFormField<String>(
        key: ValueKey('calculator-unit-$measurement'),
        initialValue: measurement,
        decoration: const InputDecoration(
          labelText: 'Unit',
          border: OutlineInputBorder(),
        ),
        items: const [
          DropdownMenuItem(value: 'g', child: Text('g')),
          DropdownMenuItem(value: 'kg', child: Text('kg')),
          DropdownMenuItem(value: 'oz', child: Text('oz')),
          DropdownMenuItem(value: 'lb', child: Text('lb')),
          DropdownMenuItem(value: 'ml', child: Text('ml')),
          DropdownMenuItem(value: 'L', child: Text('L')),
          DropdownMenuItem(value: 'fl oz', child: Text('fl oz')),
        ],
        onChanged: (value) {
          if (value != null) onMeasurementChanged(value);
        },
      ),
      const SizedBox(height: 12),
      TextFormField(
        key: ValueKey('calculator-label-$inputRevision'),
        initialValue: labelText,
        onChanged: onLabelChanged,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(
          labelText: 'Label / Brand note (optional)',
          hintText: 'e.g., Brand A',
          border: OutlineInputBorder(),
        ),
      ),
      const SizedBox(height: 16),
      Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed: onCalculate,
              child: const Text('Calculate'),
            ),
          ),
          const SizedBox(width: 12),
          OutlinedButton(onPressed: onClear, child: const Text('C')),
        ],
      ),
    ];
  }

  List<Widget> _buildPriceEntryMode({
    required double unitPrice,
    required double? displayPrice,
    required String displayLabel,
  }) {
    return [
      const SizedBox(height: 16),
      TextFormField(
        initialValue: priceText,
        onChanged: onPriceChanged,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: const InputDecoration(
          labelText: 'Price',
          prefixText: '₱ ',
          border: OutlineInputBorder(),
        ),
      ),
      const SizedBox(height: 12),
      SegmentedButton<bool>(
        segments: const [
          ButtonSegment(value: false, label: Text('Per pack')),
          ButtonSegment(value: true, label: Text('Total pack')),
        ],
        selected: {totalPackMode},
        onSelectionChanged: (selection) =>
            onTotalPackModeChanged(selection.first),
      ),
      const SizedBox(height: 12),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: TextFormField(
              key: ValueKey('price-entry-count-$totalPackMode'),
              initialValue: itemCountText,
              enabled: !totalPackMode,
              onChanged: onItemCountChanged,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Pack count',
                border: OutlineInputBorder(),
                filled: totalPackMode,
                fillColor: totalPackMode ? const Color(0xFFF2F4F3) : null,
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
              decoration: InputDecoration(
                labelText: totalPackMode ? 'Total size' : 'Size per pack',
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
          DropdownMenuItem(value: 'oz', child: Text('oz')),
          DropdownMenuItem(value: 'lb', child: Text('lb')),
          DropdownMenuItem(value: 'ml', child: Text('ml')),
          DropdownMenuItem(value: 'L', child: Text('L')),
          DropdownMenuItem(value: 'fl oz', child: Text('fl oz')),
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
                'Base unit price: ₱${unitPrice.toStringAsFixed(2)} / ${calculation.baseUnit.isEmpty ? 'unit' : calculation.baseUnit}',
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
    ];
  }

  String _equationSummary() {
    final count = int.tryParse(itemCountText.trim()) ?? 0;
    final size = double.tryParse(sizePerItemText.trim()) ?? 0;
    final total = calculation.totalBaseSize;
    return totalPackMode
        ? '₱${double.tryParse(priceText.trim())?.toStringAsFixed(2) ?? '0.00'} ÷ ${_compactNumber(size)}$measurement total'
        : '₱${double.tryParse(priceText.trim())?.toStringAsFixed(2) ?? '0.00'} ÷ ($count × ${_compactNumber(size)}$measurement = ${_compactNumber(total)}${calculation.baseUnit})';
  }

  String _calculatorSubtitle(double unitPrice) {
    return '₱${unitPrice.toStringAsFixed(2)} / ${calculation.baseUnit}  •  ${_equationSummary()}';
  }

  String _compactNumber(double value) =>
      value == value.roundToDouble() ? value.toInt().toString() : '$value';
}
