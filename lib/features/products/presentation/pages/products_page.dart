import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/formatters.dart';
import '../../../price_reports/presentation/pages/add_price_report_page.dart';
import '../../../stores/data/models/product_model.dart';
import '../../logic/products_controller.dart';
import 'product_details_page.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  late final ProductsController controller;

  @override
  void initState() {
    super.initState();
    controller = ProductsController();
    controller.loadProducts();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> _logPrice() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddPriceReportPage()),
    );
    if (result == true && mounted) controller.loadProducts();
  }

  Future<void> _openDetails(Product product) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductDetailsPage(
          product: product,
          categoryName: controller.categoryNameForProduct(product),
        ),
      ),
    );
    if (result == true && mounted) controller.loadProducts();
  }

  Widget _buildContent() {
    if (controller.isLoading && controller.products.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (controller.error != null && controller.products.isEmpty) {
      return _ErrorState(
        message: 'Could not load products.\n${controller.error}',
        onRetry: controller.loadProducts,
      );
    }
    if (controller.products.isEmpty) {
      return const _EmptyState(
        icon: Icons.shopping_basket_outlined,
        message: 'No products logged yet.',
        detail: 'Log a price to start comparing value across stores.',
      );
    }
    if (controller.filteredProducts.isEmpty) {
      return const _EmptyState(
        icon: Icons.search_off,
        message: 'No matching products found.',
      );
    }

    return RefreshIndicator(
      onRefresh: controller.loadProducts,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        itemCount: controller.filteredProducts.length,
        itemBuilder: (context, index) {
          final product = controller.filteredProducts[index];
          return _ProductSummaryCard(
            productName: product.name,
            brand: product.brand,
            category: controller.categoryNameForProduct(product),
            bestPrice: controller.bestPriceForProduct(product),
            storeCount: controller.storeCoverageForProduct(product),
            onTap: () => _openDetails(product),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) => Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text(
            'Products',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: TextField(
                onChanged: controller.setSearchQuery,
                decoration: InputDecoration(
                  hintText: 'Search products, brands, or categories...',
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
            if (controller.error != null && controller.products.isNotEmpty)
              MaterialBanner(
                content: Text(
                  'Could not refresh products: ${controller.error}',
                ),
                actions: [
                  TextButton(
                    onPressed: controller.loadProducts,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            Expanded(child: _buildContent()),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _logPrice,
          icon: const Icon(Icons.add),
          label: const Text('Log Price'),
        ),
      ),
    );
  }
}

class _ProductSummaryCard extends StatelessWidget {
  final String productName;
  final String? brand;
  final String category;
  final ProductPriceValue? bestPrice;
  final int storeCount;
  final VoidCallback onTap;

  const _ProductSummaryCard({
    required this.productName,
    required this.brand,
    required this.category,
    required this.bestPrice,
    required this.storeCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final metadata = [
      if (brand != null && brand!.trim().isNotEmpty) brand!.trim(),
      if (category != 'Uncategorized') category,
    ];
    final unitPrice = bestPrice?.calculation.displayUnitPrice;
    return Card(
      color: Colors.white,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFE8E8E8)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: Color(0xFFE8F6EB),
                    child: Icon(
                      Icons.shopping_basket_outlined,
                      color: Color(0xFF38A653),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          productName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (metadata.isNotEmpty)
                          Text(
                            metadata.join(' · '),
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 13,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Colors.grey),
                ],
              ),
              const Divider(height: 24),
              if (bestPrice == null)
                const Text(
                  'No prices recorded yet.',
                  style: TextStyle(color: Colors.grey),
                )
              else ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Lowest unit price',
                            style: TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            unitPrice == null
                                ? 'Unit price unavailable'
                                : '${Formatters.currency(unitPrice)} / '
                                      '${bestPrice!.calculation.displayUnitLabel}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Color(0xFF258642),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      bestPrice!.storeName,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${Formatters.currency(bestPrice!.report.price)} • '
                  '${bestPrice!.packBreakdown}',
                  style: const TextStyle(color: Colors.black87),
                ),
              ],
              const SizedBox(height: 10),
              Text(
                'Tracked at $storeCount ${storeCount == 1 ? 'store' : 'stores'}',
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  final String? detail;

  const _EmptyState({required this.icon, required this.message, this.detail});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 44, color: Colors.grey),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          if (detail != null) ...[
            const SizedBox(height: 6),
            Text(
              detail!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ],
      ),
    ),
  );
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    ),
  );
}
