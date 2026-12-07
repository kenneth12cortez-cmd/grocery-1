import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/formatters.dart';
import '../../data/models/price_report_model.dart';
import '../../../stores/data/models/store_model.dart';

class PriceEntryEditValues {
  final int storeId;
  final double price;
  final int itemCount;
  final double sizePerItem;
  final String measurement;

  const PriceEntryEditValues({
    required this.storeId,
    required this.price,
    required this.itemCount,
    required this.sizePerItem,
    required this.measurement,
  });
}

Future<PriceEntryEditValues?> showPriceEntryEditSheet({
  required BuildContext context,
  required PriceReport entry,
  required List<Store> stores,
}) async {
  final formKey = GlobalKey<FormState>();
  var selectedStoreId = entry.storeId;
  var measurement = entry.measurement;
  var priceText = entry.price.toString();
  var countText = entry.itemCount.toString();
  var sizeText = entry.sizePerItem.toString();
  final measurements = <String>{
    entry.measurement,
    'g',
    'kg',
    'oz',
    'lb',
    'ml',
    'L',
    'fl oz',
    'pcs',
  }.toList(growable: false);

  return showModalBottomSheet<PriceEntryEditValues>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) => StatefulBuilder(
      builder: (context, setState) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Form(
          key: formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Edit Price Entry',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<int?>(
                  isExpanded: true,
                  initialValue:
                      stores.any((store) => store.id == selectedStoreId)
                      ? selectedStoreId
                      : null,
                  decoration: const InputDecoration(
                    labelText: 'Store',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(14)),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  items: stores
                      .map(
                        (store) => DropdownMenuItem<int?>(
                          value: store.id,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: MediaQuery.sizeOf(context).width - 40,
                            ),
                            child: Row(
                              children: [
                                Text(store.displayEmoji),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    store.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                      .toList(growable: false),
                  validator: (value) =>
                      value == null ? 'Select a store.' : null,
                  onChanged: (value) => setState(() {
                    selectedStoreId = value ?? selectedStoreId;
                  }),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const ValueKey('edit-price-entry-price'),
                  initialValue: priceText,
                  onChanged: (value) => priceText = value,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Price',
                    prefixText: '₱ ',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(14)),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  validator: (value) {
                    final price = double.tryParse(value?.trim() ?? '');
                    if (price == null || !price.isFinite || price <= 0) {
                      return 'Price must be greater than zero.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const ValueKey('edit-price-entry-count'),
                  initialValue: countText,
                  onChanged: (value) => countText = value,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Item Count',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(14)),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  validator: (value) {
                    final itemCount = int.tryParse(value?.trim() ?? '');
                    if (itemCount == null || itemCount < 1) {
                      return 'Item count must be at least one.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        key: const ValueKey('edit-price-entry-size'),
                        initialValue: sizeText,
                        onChanged: (value) => sizeText = value,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Size per Item',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(14)),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        validator: (value) {
                          final size = double.tryParse(value?.trim() ?? '');
                          if (size == null || !size.isFinite || size <= 0) {
                            return 'Size must be greater than zero.';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: measurement,
                        decoration: const InputDecoration(
                          labelText: 'Measurement',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(14)),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        items: measurements
                            .map(
                              (unit) => DropdownMenuItem(
                                value: unit,
                                child: Text(unit),
                              ),
                            )
                            .toList(growable: false),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => measurement = value);
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                OverflowBar(
                  alignment: MainAxisAlignment.end,
                  spacing: 8,
                  overflowAlignment: OverflowBarAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(sheetContext),
                      child: const Text('Cancel'),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        if (!formKey.currentState!.validate()) return;
                        Navigator.pop(
                          sheetContext,
                          PriceEntryEditValues(
                            storeId: selectedStoreId,
                            price: double.parse(priceText.trim()),
                            itemCount: int.parse(countText.trim()),
                            sizePerItem: double.parse(sizeText.trim()),
                            measurement: measurement,
                          ),
                        );
                      },
                      child: const Text('Save Entry'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

Future<bool> confirmPriceEntryDeletion({
  required BuildContext context,
  required PriceReport entry,
  required String storeName,
}) async {
  final localDate = entry.recordedAt.toLocal();
  final date =
      '${localDate.year.toString().padLeft(4, '0')}-'
      '${localDate.month.toString().padLeft(2, '0')}-'
      '${localDate.day.toString().padLeft(2, '0')}';
  final packSize = entry.itemCount == 1
      ? '${entry.sizePerItem} ${entry.measurement}'
      : '${entry.itemCount} × ${entry.sizePerItem} ${entry.measurement}';
  return await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Delete Price Entry?'),
          content: Text(
            'Store: $storeName\n'
            'Shelf price: ${Formatters.currency(entry.price)}\n'
            'Pack size: $packSize\n'
            'Date: $date\n\n'
            'This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Delete Entry'),
            ),
          ],
        ),
      ) ??
      false;
}
