import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/formatters.dart';
import '../../../price_reports/data/models/price_report_model.dart';
import '../../../price_reports/presentation/pages/add_price_report_page.dart';
import '../../../price_reports/presentation/widgets/price_entry_actions.dart';
import '../../../stores/data/models/product_model.dart';
import '../../data/products_repository.dart';
import '../../logic/products_controller.dart';
import '../widgets/edit_product_dialog.dart';

class ProductDetailsPage extends StatefulWidget {
  final Product product;
  final String categoryName;
  final ProductsRepository? repository;

  const ProductDetailsPage({
    super.key,
    required this.product,
    this.categoryName = 'Uncategorized',
    this.repository,
  });

  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  late final ProductDetailsController controller;
  bool _hasLoggedPrice = false;
  bool _wasProductEdited = false;

  @override
  void initState() {
    super.initState();
    controller = ProductDetailsController(
      product: widget.product,
      repository: widget.repository,
    );
    controller.loadDetails();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> _logPrice() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddPriceReportPage(
          productId: controller.product.id,
          productName: controller.product.name,
          brand: controller.product.brand,
        ),
      ),
    );
    if (result == true && mounted) {
      _hasLoggedPrice = true;
      await controller.loadDetails();
    }
  }

  Future<void> _editProduct() async {
    final categories = await controller.loadCategories();
    if (!mounted) return;
    if (categories == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            controller.error ?? 'Could not load product categories.',
          ),
        ),
      );
      return;
    }
    final values = await showDialog<ProductFormValues>(
      context: context,
      builder: (context) => EditProductDialog(
        product: controller.product,
        categories: categories,
      ),
    );
    if (values == null || !mounted) return;
    final success = await controller.updateProduct(
      name: values.name,
      brand: values.brand,
      categoryId: values.categoryId,
      emoji: values.emoji,
    );
    if (!mounted) return;
    if (success) {
      setState(() => _wasProductEdited = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Product updated successfully.')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(controller.error ?? 'Failed to update product.'),
        ),
      );
    }
  }

  Future<void> _deleteProduct() async {
    final recordCount = await controller.priceRecordCount();
    if (!mounted) return;
    if (recordCount == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            controller.error ?? "Could not count this product's price records.",
          ),
        ),
      );
      return;
    }
    final reportDescription = recordCount == 1
        ? '1 price record exists'
        : '$recordCount price records exist';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Product?'),
        content: Text(
          '$reportDescription across all stores. Deleting this product will '
          'permanently remove ${recordCount == 1 ? 'it' : 'all of them'}; '
          'the stores themselves will be kept.\n\nThis action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete Product'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final success = await controller.deleteProduct();
    if (!mounted) return;
    if (success) {
      _hasLoggedPrice = false;
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(controller.error ?? 'Failed to delete product.'),
        ),
      );
    }
  }

  Future<void> _editPriceEntry(PriceReport entry) async {
    final values = await showPriceEntryEditSheet(
      context: context,
      entry: entry,
      stores: controller.stores,
    );
    if (values == null || !mounted) return;
    final success = await controller.updatePriceEntry(
      entry: entry,
      storeId: values.storeId,
      price: values.price,
      itemCount: values.itemCount,
      sizePerItem: values.sizePerItem,
      measurement: values.measurement,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Price entry updated successfully.'
              : controller.error ?? 'Failed to update price entry.',
        ),
      ),
    );
  }

  Future<void> _deletePriceEntry(PriceReport entry, String storeName) async {
    final confirmed = await confirmPriceEntryDeletion(
      context: context,
      entry: entry,
      storeName: storeName,
    );
    if (!confirmed || !mounted) return;
    final success = await controller.deletePriceEntry(entry);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Price entry deleted successfully.'
              : controller.error ?? 'Failed to delete price entry.',
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (controller.isLoading && controller.reports.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (controller.error != null && controller.reports.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Could not load product prices.\n${controller.error}',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: controller.loadDetails,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: controller.loadDetails,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          if (controller.error != null)
            MaterialBanner(
              content: Text('Could not refresh prices: ${controller.error}'),
              actions: [
                TextButton(
                  onPressed: controller.loadDetails,
                  child: const Text('Retry'),
                ),
              ],
            ),
          _comparisonSummary(),
          _sectionTitle('Store-by-store value ranking'),
          if (controller.comparisons.isEmpty)
            _emptySectionMessage(
              controller.reports.isEmpty
                  ? 'No active prices logged'
                  : 'No comparable store prices available.',
            )
          else
            ...controller.comparisons.map(_comparisonCard),
          const SizedBox(height: 12),
          _sectionTitle('Price & shrinkflation history'),
          if (controller.history.isEmpty)
            _emptySectionMessage('No price history recorded for this product.')
          else
            ...controller.history.map(_historyCard),
        ],
      ),
    );
  }

  Widget _emptySectionMessage(String message) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(message, style: const TextStyle(color: Colors.grey)),
  );

  Widget _comparisonSummary() {
    final metrics = controller.metrics;
    final lowest = metrics.lowestCurrent;
    final unitLabel = metrics.unitLabel;
    final lowestPrice = lowest?.calculation.displayUnitPrice;
    final average = metrics.averageUnitPrice;
    final spread = metrics.maxSpreadPercent;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _MetricTile(
              label: 'Lowest Current',
              value: lowestPrice == null || unitLabel == null
                  ? '—'
                  : '${Formatters.currency(lowestPrice)} / $unitLabel',
              detail: lowest?.storeName ?? '',
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _MetricTile(
              label: 'Store Average',
              value: average == null || unitLabel == null
                  ? '—'
                  : '${Formatters.currency(average)} / $unitLabel',
              detail: metrics.storeCount == 1 ? '1 store' : '',
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _MetricTile(
              label: 'Max Spread',
              value: metrics.storeCount == 0
                  ? '—'
                  : metrics.storeCount == 1
                  ? 'Single store'
                  : spread == null
                  ? '—'
                  : '${spread.toStringAsFixed(1)}%',
              detail: metrics.storeCount == 1 ? '' : 'vs. lowest',
            ),
          ),
        ],
      ),
    );
  }

  Widget _comparisonCard(ProductStoreComparison item) {
    final unitPrice = item.calculation.displayUnitPrice;
    return Card(
      color: item.isBestValue ? const Color(0xFFF1FAF3) : Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: item.isBestValue
              ? const Color(0xFF8ACD98)
              : const Color(0xFFE8E8E8),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.storeName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (item.isBestValue)
                  const _ValueBadge(label: 'BEST VALUE')
                else if (item.moreExpensivePercent != null)
                  Text(
                    '+${item.moreExpensivePercent!.toStringAsFixed(1)}%',
                    style: const TextStyle(
                      color: Color(0xFF9A5A24),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              Formatters.currency(item.report.price),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            Text(item.packBreakdown),
            const SizedBox(height: 4),
            Text(
              _unitPriceLabel(unitPrice, item.calculation.displayUnitLabel),
              style: const TextStyle(color: Color(0xFF258642)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _historyCard(ProductHistoryEntry item) {
    final report = item.report;
    final localDate = report.recordedAt.toLocal();
    final date =
        '${localDate.year.toString().padLeft(4, '0')}-'
        '${localDate.month.toString().padLeft(2, '0')}-'
        '${localDate.day.toString().padLeft(2, '0')}';
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFE8E8E8)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    date,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                Flexible(
                  child: Text(
                    item.storeName,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Price entry options',
                  onSelected: (value) {
                    if (value == 'edit') _editPriceEntry(report);
                    if (value == 'delete') {
                      _deletePriceEntry(report, item.storeName);
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'edit', child: Text('Edit Entry')),
                    PopupMenuItem(value: 'delete', child: Text('Delete Entry')),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${Formatters.currency(report.price)} • ${item.packBreakdown}',
            ),
            Text(
              _unitPriceLabel(
                item.calculation.displayUnitPrice,
                item.calculation.displayUnitLabel,
              ),
            ),
            if (item.changeLabel != null) ...[
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    item.isShrinkflation
                        ? Icons.warning_amber_rounded
                        : Icons.trending_up,
                    size: 17,
                    color: item.isShrinkflation
                        ? const Color(0xFFB36B00)
                        : Colors.grey,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      item.changeLabel!,
                      style: TextStyle(
                        color: item.isShrinkflation
                            ? const Color(0xFF9A5A00)
                            : Colors.grey[700],
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 10, top: 8),
    child: Text(
      title,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: !_hasLoggedPrice,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _hasLoggedPrice) {
          _hasLoggedPrice = false;
          Navigator.of(context).pop(true);
        }
      },
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, child) {
          final product = controller.product;
          final brand = product.brand?.trim();
          String? updatedCategoryName;
          if (_wasProductEdited && product.categoryId != null) {
            for (final category in controller.categories) {
              if (category.id == product.categoryId) {
                updatedCategoryName = category.name;
                break;
              }
            }
          }
          final resolvedCategory = _wasProductEdited
              ? updatedCategoryName ?? 'Uncategorized'
              : widget.categoryName;
          final subtitle = [
            if (brand != null && brand.isNotEmpty) brand,
            if (resolvedCategory != 'Uncategorized') resolvedCategory,
          ].join(' · ');
          return Scaffold(
            backgroundColor: Colors.white,
            appBar: AppBar(
              title: Text(product.name),
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
              elevation: 0,
              actions: [
                PopupMenuButton<String>(
                  tooltip: 'Product options',
                  onSelected: (value) {
                    if (value == 'edit') _editProduct();
                    if (value == 'delete') _deleteProduct();
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'edit', child: Text('Edit Product')),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text('Delete Product'),
                    ),
                  ],
                ),
              ],
            ),
            body: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Color(0xFFE8F6EB),
                        child: Text(
                          product.displayEmoji,
                          style: const TextStyle(fontSize: 24),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (subtitle.isNotEmpty)
                              Text(
                                subtitle,
                                style: const TextStyle(color: Colors.grey),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: ElevatedButton.icon(
                      onPressed: _logPrice,
                      icon: const Icon(Icons.add),
                      label: const Text('Log Price for This Product'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF38A653),
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ),
                Expanded(child: _buildBody()),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ValueBadge extends StatelessWidget {
  final String label;

  const _ValueBadge({required this.label});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: const Color(0xFF38A653),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 10,
        fontWeight: FontWeight.bold,
      ),
    ),
  );
}

class _MetricTile extends StatelessWidget {
  final String label;
  final String value;
  final String detail;

  const _MetricTile({
    required this.label,
    required this.value,
    required this.detail,
  });

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 78),
    padding: const EdgeInsets.all(9),
    decoration: BoxDecoration(
      color: const Color(0xFFF6F8F6),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Colors.grey, fontSize: 10),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
        ),
        if (detail.isNotEmpty)
          Text(
            detail,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.grey, fontSize: 10),
          ),
      ],
    ),
  );
}

String _unitPriceLabel(double? price, String displayUnit) {
  if (price == null || displayUnit.isEmpty) return 'Unit price unavailable';
  return '${Formatters.currency(price)} / $displayUnit';
}
