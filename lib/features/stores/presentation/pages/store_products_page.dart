import 'package:material_ui/material_ui.dart';

import '../../../price_reports/presentation/pages/add_price_report_page.dart';
import '../../data/models/product_model.dart';
import '../../logic/store_products_controller.dart';
import '../widgets/store_product_card.dart';

class StoreProductsPage extends StatefulWidget {
  final int storeId;
  final String storeName;

  const StoreProductsPage({
    super.key,
    required this.storeId,
    required this.storeName,
  });

  @override
  State<StoreProductsPage> createState() => _StoreProductsPageState();
}

class _StoreProductsPageState extends State<StoreProductsPage> {
  late final StoreProductsController controller;

  @override
  void initState() {
    super.initState();
    controller = StoreProductsController(storeId: widget.storeId);
    controller.loadProducts();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> openPriceReport({Product? product}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddPriceReportPage(
          storeId: widget.storeId,
          storeName: widget.storeName,
          productId: product?.id,
          productName: product?.name,
          brand: product?.brand,
        ),
      ),
    );

    if (result == true && mounted) {
      controller.loadProducts();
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
          title: Text(widget.storeName),
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
          actions: [
            TextButton.icon(
              onPressed: () => openPriceReport(),
              icon: const Icon(Icons.add),
              label: const Text('Add Price Entry'),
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
