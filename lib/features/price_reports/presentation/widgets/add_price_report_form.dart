import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_ui_components.dart';
import '../../../../core/widgets/emoji_picker_field.dart';
import '../../../calculator/presentation/widgets/unit_calculator_card.dart';
import '../../logic/add_price_report_controller.dart';

class AddPriceReportForm extends StatelessWidget {
  final AddPriceReportController controller;
  final VoidCallback onSubmit;
  final VoidCallback onPickDate;
  final VoidCallback onAddStore;

  const AddPriceReportForm({
    super.key,
    required this.controller,
    required this.onSubmit,
    required this.onPickDate,
    required this.onAddStore,
  });

  @override
  Widget build(BuildContext context) {
    final currentProductId =
        controller.products.any(
          (product) => product.id == controller.selectedProductId,
        )
        ? controller.selectedProductId
        : null;
    final currentStoreId =
        controller.stores.any((store) => store.id == controller.selectedStoreId)
        ? controller.selectedStoreId
        : null;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DropdownButtonFormField<int?>(
            isExpanded: true,
            key: ValueKey(
              'product-${controller.products.length}-$currentProductId',
            ),
            initialValue: currentProductId,
            decoration: const InputDecoration(
              labelText: 'Product',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(14)),
                borderSide: BorderSide.none,
              ),
            ),
            items: [
              const DropdownMenuItem<int?>(
                value: null,
                child: Text('Enter a new product'),
              ),
              ...controller.products.map(
                (product) => DropdownMenuItem<int?>(
                  value: product.id,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.sizeOf(context).width - 40,
                    ),
                    child: Row(
                      children: [
                        Text(product.displayEmoji),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            product.brand == null || product.brand!.isEmpty
                                ? product.name
                                : '${product.name} (${product.brand})',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
            onChanged: controller.setSelectedProductId,
          ),
          if (controller.isNewProduct) ...[
            const SizedBox(height: 12),
            TextFormField(
              key: const ValueKey('new-product-name'),
              initialValue: controller.productName,
              onChanged: controller.setProductName,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Product name',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(14)),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 8),
            EmojiPickerField(
              value: controller.emoji,
              defaultEmoji: '🛒',
              kind: EmojiPickerKind.product,
              onChanged: controller.setProductEmoji,
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const ValueKey('new-product-brand'),
              initialValue: controller.brand,
              onChanged: controller.setBrand,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Brand (optional)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(14)),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (controller.categories.isNotEmpty)
              DropdownButtonFormField<int>(
                isExpanded: true,
                key: ValueKey(
                  'category-${controller.categories.length}-${controller.selectedCategoryId}',
                ),
                initialValue:
                    controller.categories.any(
                      (category) =>
                          category.id == controller.selectedCategoryId,
                    )
                    ? controller.selectedCategoryId
                    : null,
                decoration: const InputDecoration(
                  labelText: 'Product category',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(14)),
                    borderSide: BorderSide.none,
                  ),
                ),
                items: controller.categories
                    .map(
                      (category) => DropdownMenuItem<int>(
                        value: category.id,
                        child: Text(category.name),
                      ),
                    )
                    .toList(growable: false),
                onChanged: controller.setSelectedCategoryId,
              )
            else
              const Text('No product categories are available.'),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<int>(
                  isExpanded: true,
                  key: ValueKey(
                    'store-${controller.stores.length}-$currentStoreId',
                  ),
                  initialValue: currentStoreId,
                  decoration: const InputDecoration(
                    labelText: 'Store',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(14)),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  items: controller.stores
                      .map(
                        (store) => DropdownMenuItem<int>(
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
                  onChanged: controller.setSelectedStoreId,
                ),
              ),
              const SizedBox(width: 8),
              AppPrimaryAction(
                onPressed: controller.isCreatingStore ? null : onAddStore,
                label: 'Add',
              ),
            ],
          ),
          if (controller.isCreatingStore)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: LinearProgressIndicator(),
            ),
          if (controller.isLoading) ...[
            const SizedBox(height: 12),
            const LinearProgressIndicator(),
          ],
          if (controller.optionsError != null) ...[
            const SizedBox(height: 12),
            Text(
              controller.optionsError!,
              style: const TextStyle(color: Colors.red),
            ),
            TextButton(
              onPressed: controller.loadFormOptions,
              child: const Text('Try again'),
            ),
          ],
          const SizedBox(height: 20),
          UnitCalculatorCard(
            priceText: controller.priceText,
            itemCountText: controller.itemCountText,
            sizePerItemText: controller.sizePerItemText,
            totalPackMode: controller.totalPackMode,
            measurement: controller.measurement,
            calculation: controller.unitPricePreview,
            onPriceChanged: controller.setPriceText,
            onItemCountChanged: controller.setItemCountText,
            onSizePerItemChanged: controller.setSizePerItemText,
            onTotalPackModeChanged: controller.setTotalPackMode,
            onMeasurementChanged: controller.setMeasurement,
          ),
          const SizedBox(height: 20),
          const Text(
            'Date recorded',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: onPickDate,
            icon: const Icon(Icons.calendar_today_outlined),
            label: Text(
              MaterialLocalizations.of(context)
                  .formatMediumDate(controller.recordedAt),
            ),
          ),
          const SizedBox(height: 20),
          TextFormField(
            initialValue: controller.notesText,
            onChanged: controller.setNotesText,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Notes (optional)',
              hintText: 'Add additional information...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(14)),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: controller.isSubmitting ? null : onSubmit,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              child: controller.isSubmitting
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(
                      controller.isEditing
                          ? 'Update Price Entry'
                          : 'Save Price Entry',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
