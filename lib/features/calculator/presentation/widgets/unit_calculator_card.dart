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
          color: const Color(0xFFE6F7EF),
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
                      : '— / ${measurement == 'g' || measurement == 'kg' || measurement == 'oz' || measurement == 'lb'
                            ? '100g'
                            : measurement == 'ml' || measurement == 'L' || measurement == 'fl oz'
                            ? '100ml'
                            : 'unit'}',
                  style: const TextStyle(
                    color: Color(0xFF047857),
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
                    color: Color(0xFF53645A),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      const SizedBox(height: 16),
      _packModeSelector(),
      const SizedBox(height: 12),
      TextFormField(
        key: ValueKey('calculator-price-$inputRevision'),
        initialValue: priceText,
        onChanged: onPriceChanged,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: 'Price',
          prefixText: '₱ ',
          border: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(14)),
            borderSide: BorderSide.none,
          ),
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
              onChanged: onItemCountChanged,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Count / Pieces',
                border: const OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(14)),
                  borderSide: BorderSide.none,
                ),
                errorText: itemCountError,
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
                labelText: 'Size',
                border: const OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(14)),
                  borderSide: BorderSide.none,
                ),
                errorText: sizeError,
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      DropdownButtonFormField<String>(
        isExpanded: true,
        key: ValueKey('calculator-unit-$measurement'),
        initialValue: measurement,
        decoration: const InputDecoration(
          labelText: 'Unit',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(14)),
            borderSide: BorderSide.none,
          ),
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
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(14)),
            borderSide: BorderSide.none,
          ),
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
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(14)),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      const SizedBox(height: 12),
      _packModeSelector(),
      const SizedBox(height: 12),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: TextFormField(
              key: const ValueKey('price-entry-count'),
              initialValue: itemCountText,
              onChanged: onItemCountChanged,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Count / Pieces',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(14)),
                  borderSide: BorderSide.none,
                ),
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
                labelText: 'Size',
                border: const OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(14)),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      DropdownButtonFormField<String>(
        isExpanded: true,
        initialValue: measurement,
        decoration: const InputDecoration(
          labelText: 'Unit',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(14)),
            borderSide: BorderSide.none,
          ),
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
              if (_itemCount > 1) ...[
                const SizedBox(height: 4),
                Text(
                  _perPieceSummary(),
                  style: const TextStyle(color: Colors.black54),
                ),
              ],
            ],
          ),
        ),
      ),
    ];
  }

  Widget _packModeSelector() => LayoutBuilder(
    builder: (context, constraints) {
      if (constraints.maxWidth < 340) {
        return DropdownButtonFormField<bool>(
          isExpanded: true,
          initialValue: totalPackMode,
          decoration: const InputDecoration(
            labelText: 'Price mode',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(14)),
              borderSide: BorderSide.none,
            ),
          ),
          items: const [
            DropdownMenuItem(value: false, child: Text('Per item')),
            DropdownMenuItem(value: true, child: Text('Whole pack total')),
          ],
          onChanged: (value) {
            if (value != null) onTotalPackModeChanged(value);
          },
        );
      }

      return SegmentedButton<bool>(
        segments: const [
          ButtonSegment(value: false, label: Text('Per item')),
          ButtonSegment(value: true, label: Text('Whole pack total')),
        ],
        selected: {totalPackMode},
        onSelectionChanged: (selection) =>
            onTotalPackModeChanged(selection.first),
      );
    },
  );

  String _equationSummary() {
    final count = int.tryParse(itemCountText.trim()) ?? 0;
    final size = double.tryParse(sizePerItemText.trim()) ?? 0;
    final total = calculation.totalBaseSize;
    return totalPackMode
        ? '₱${double.tryParse(priceText.trim())?.toStringAsFixed(2) ?? '0.00'} ÷ ${_compactNumber(size)}$measurement total'
        : '₱${double.tryParse(priceText.trim())?.toStringAsFixed(2) ?? '0.00'} ÷ ($count × ${_compactNumber(size)}$measurement = ${_compactNumber(total)}${calculation.baseUnit})';
  }

  String _calculatorSubtitle(double unitPrice) {
    return '₱${unitPrice.toStringAsFixed(2)} / ${calculation.baseUnit}  •  ${_equationSummary()}${_perPieceSuffix()}';
  }

  int get _itemCount => int.tryParse(itemCountText.trim()) ?? 0;

  double get _sizePerItem {
    final size = double.tryParse(sizePerItemText.trim()) ?? 0;
    return totalPackMode && _itemCount > 0 ? size / _itemCount : size;
  }

  String _perPieceSummary() =>
      '₱${_pricePerPiece.toStringAsFixed(2)} / pc • ${_compactNumber(_sizePerItem)}$measurement / pc';

  String _perPieceSuffix() =>
      _itemCount > 1 ? '  •  ${_perPieceSummary()}' : '';

  double get _pricePerPiece =>
      (double.tryParse(priceText.trim()) ?? 0) /
      (_itemCount > 0 ? _itemCount : 1);

  String _compactNumber(double value) =>
      value == value.roundToDouble() ? value.toInt().toString() : '$value';
}
