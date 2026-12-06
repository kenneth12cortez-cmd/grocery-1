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

  Future<void> openPriceReport(Product product) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddPriceReportPage(
          storeId: widget.storeId,
          storeName: widget.storeName,
          productId: product.id,
          productName: product.name,
          brand: product.brand,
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
        ...products.map(
          (product) => StoreProductCard(
            product: product,
            reports: controller.reportsForProduct(product.id),
            onTap: () => openPriceReport(product),
          ),
        ),
      ],
    );
  }

  Widget _buildContent() {
    if (controller.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF58B86B)),
      );
    }

    if (controller.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text(
            'Failed to load products and prices:\n${controller.error}',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    if (controller.products.isEmpty) {
      return const Center(child: Text('No products available.'));
    }

    return ListView(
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
        ),
        body: _buildContent(),
      ),
    );
  }
}
