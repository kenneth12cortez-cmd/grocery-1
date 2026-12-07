import 'package:material_ui/material_ui.dart';

import '../../../price_reports/presentation/pages/add_price_report_page.dart';
import '../../../price_reports/presentation/widgets/price_entry_actions.dart';
import '../../../price_reports/data/models/price_report_model.dart';
import '../../data/models/product_model.dart';
import '../../data/models/store_model.dart';
import '../../logic/stores_controller.dart';
import '../../logic/store_products_controller.dart';
import '../widgets/add_store_dialog.dart';
import '../widgets/store_product_card.dart';

class StoreDetailsPage extends StatefulWidget {
  final Store store;

  const StoreDetailsPage({super.key, required this.store});

  @override
  State<StoreDetailsPage> createState() => _StoreDetailsPageState();
}

class _StoreDetailsPageState extends State<StoreDetailsPage> {
  late final StoreProductsController controller;
  late final StoresController storeController;
  late Store store;

  @override
  void initState() {
    super.initState();
    store = widget.store;
    controller = StoreProductsController(storeId: store.id);
    storeController = StoresController();
    controller.loadProducts();
  }

  @override
  void dispose() {
    controller.dispose();
    storeController.dispose();
    super.dispose();
  }

  Future<void> openPriceReport({Product? product}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddPriceReportPage(
          storeId: store.id,
          storeName: store.name,
          productId: product?.id,
          productName: product?.name,
          brand: product?.brand,
        ),
      ),
    );

    if (mounted) await controller.loadProducts();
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
      selectedStoreId: values.storeId,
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

  Future<void> _deletePriceEntry(PriceReport entry) async {
    final confirmed = await confirmPriceEntryDeletion(
      context: context,
      entry: entry,
      storeName: controller.storeNameForId(entry.storeId),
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

  Future<void> _editStore() async {
    final values = await showDialog<StoreFormValues>(
      context: context,
      builder: (context) => AddStoreDialog(initialStore: store),
    );
    if (values == null || !mounted) return;
    final success = await storeController.updateStore(
      store.id,
      name: values.name,
      emoji: values.emoji,
    );
    if (!mounted) return;
    if (success) {
      setState(() {
        store = store.copyWith(name: values.name, emoji: values.emoji);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Store updated successfully.')),
      );
      await controller.loadProducts();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(storeController.error ?? 'Failed to update store.'),
        ),
      );
    }
  }

  Future<void> _deleteStore() async {
    final recordCount = await storeController.priceRecordCount(store.id);
    if (!mounted) return;
    if (recordCount == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            storeController.error ??
                "Could not count this store's price records.",
          ),
        ),
      );
      return;
    }
    final reportDescription = recordCount == 1
        ? '1 price record is'
        : '$recordCount price records are';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Store?'),
        content: Text(
          '$reportDescription logged at ${store.name}. Deleting this store '
          'will permanently remove ${recordCount == 1 ? 'it' : 'them'}; '
          'global products will be kept.\n\nThis action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete Store'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final success = await storeController.deleteStore(store.id);
    if (!mounted) return;
    if (success) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(storeController.error ?? 'Failed to delete store.'),
        ),
      );
    }
  }

  Widget _buildProductSection(String title, List<Product> products) {
    if (products.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 8),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF38A653),
            ),
          ),
        ),
        ...products.map((product) {
          final reports = controller.reportsForProduct(product.id);

          return StoreProductCard(
            product: product,
            categoryName: controller.categoryNameForProduct(product),
            reports: reports,
            comparisonReports: controller.comparisonReportsForProduct(
              product.id,
            ),
            storeNameForId: controller.storeNameForId,
            onTap: () => openPriceReport(product: product),
            onEditEntry: _editPriceEntry,
            onDeleteEntry: _deletePriceEntry,
          );
        }),
      ],
    );
  }

  Widget _buildContent() {
    if (controller.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF58B86B)),
      );
    }

    if (controller.error != null && controller.products.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Failed to load products and prices:\n${controller.error}',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: controller.loadProducts,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (controller.products.isEmpty) {
      return const Center(
        child: Text('No price entries recorded for this store yet.'),
      );
    }

    if (controller.filteredProducts.isEmpty) {
      final emptyState = const Center(
        child: Text('No matching products found.'),
      );
      if (controller.error == null) return emptyState;
      return Column(
        children: [
          _loadErrorBanner(),
          Expanded(child: emptyState),
        ],
      );
    }

    final productList = ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Select a product to submit its price.',
          style: TextStyle(color: Colors.grey, fontSize: 14),
        ),
        const SizedBox(height: 15),
        ...controller.categories.map((category) {
          return _buildProductSection(
            category.name,
            controller.productsForCategory(category.id),
          );
        }),
        _buildProductSection(
          'Uncategorized',
          controller.productsForCategory(null),
        ),
      ],
    );
    if (controller.error == null) return productList;
    return Column(
      children: [
        _loadErrorBanner(),
        Expanded(child: productList),
      ],
    );
  }

  Widget _loadErrorBanner() {
    return MaterialBanner(
      content: Text(
        'Failed to refresh products and prices: ${controller.error}',
      ),
      actions: [
        TextButton(
          onPressed: controller.loadProducts,
          child: const Text('Retry'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) => Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: const Color(0xFFE8F6EB),
                child: Text(
                  store.displayEmoji,
                  style: const TextStyle(fontSize: 18),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(store.name, overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
          actions: [
            TextButton.icon(
              onPressed: () => openPriceReport(),
              icon: const Icon(Icons.add),
              label: const Text('Add Price Entry'),
            ),
            PopupMenuButton<String>(
              tooltip: 'Store options',
              onSelected: (value) {
                if (value == 'edit') _editStore();
                if (value == 'delete') _deleteStore();
              },
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'edit', child: Text('Edit Store')),
                PopupMenuItem(value: 'delete', child: Text('Delete Store')),
              ],
            ),
          ],
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: TextField(
                onChanged: controller.setSearchQuery,
                decoration: InputDecoration(
                  hintText: 'Search products or brands...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: const Color(0xFFF5F5F5),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            Expanded(child: _buildContent()),
          ],
        ),
      ),
    );
  }
}
