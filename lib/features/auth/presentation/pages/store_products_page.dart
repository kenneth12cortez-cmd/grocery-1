
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'add_price_report_page.dart';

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
  late Future<Map<String, dynamic>> productsFuture;

  @override
  void initState() {
    super.initState();
    productsFuture = loadProducts();
  }

  // Load categories, products, and price reports from Supabase
  Future<Map<String, dynamic>> loadProducts() async {
    final client = Supabase.instance.client;

    final categories = await client
        .from('categories')
        .select('category_id, category_name')
        .order('category_id');

    final products = await client
        .from('products')
        .select('product_id, product_name, brand, category_id')
        .order('category_id')
        .order('product_id');

    final reports = await client
        .from('price_records')
        .select('product_id, price, notes, created_at')
        .eq('store_id', widget.storeId)
        .order('created_at', ascending: false);

    return {
      'categories': categories,
      'products': products,
      'reports': reports,
    };
  }

  // Open the price report form for the selected product
  Future<void> openPriceReport(Map<String, dynamic> product) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddPriceReportPage(
          storeId: widget.storeId,
          storeName: widget.storeName,
          productId: product['product_id'],
          productName: product['product_name'],
          brand: product['brand'] ?? '',
        ),
      ),
    );

    if (result == true && mounted) {
      setState(() {
        productsFuture = loadProducts();
      });
    }
  }

  // Display the submitted reports for a product
  Widget buildPriceReports(List<Map<String, dynamic>> reports) {
    if (reports.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 8, bottom: 4),
        child: Text(
          'No prices reported yet.',
          style: TextStyle(
            color: Colors.grey,
            fontSize: 13,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: reports.map((report) {
        final price = (report['price'] as num).toDouble();
        final notes = report['notes'] as String?;
        final date = report['created_at']?.toString() ?? '';

        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(top: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F8F3),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Reported price and date
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '₱${price.toStringAsFixed(2)}',
                    style: const TextStyle(
                      color: Color(0xFF38A653),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    date,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),

              // Optional report notes
              if (notes != null && notes.trim().isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  notes,
                  style: const TextStyle(fontSize: 13),
                ),
              ],
            ],
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(widget.storeName),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),

      // Display products and their submitted prices
      body: FutureBuilder<Map<String, dynamic>>(
        future: productsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF58B86B),
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Failed to load products and prices:\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: Text('No data available.'),
            );
          }

          final categories =
              List<Map<String, dynamic>>.from(
            snapshot.data!['categories'],
          );

          final products =
              List<Map<String, dynamic>>.from(
            snapshot.data!['products'],
          );

          final reports =
              List<Map<String, dynamic>>.from(
            snapshot.data!['reports'],
          );

          if (products.isEmpty) {
            return const Center(
              child: Text('No products available.'),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Page description
              const Text(
                'Select a product to submit its price.',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 15),

              // Display products by category
              ...categories.map((category) {
                final categoryProducts = products.where((product) {
                  return product['category_id'] ==
                      category['category_id'];
                }).toList();

                if (categoryProducts.isEmpty) {
                  return const SizedBox.shrink();
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(
                        top: 12,
                        bottom: 8,
                      ),
                      child: Text(
                        category['category_name'],
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF38A653),
                        ),
                      ),
                    ),

                    ...categoryProducts.map((product) {
                      // Find reports belonging to this product
                      final productReports = reports.where((report) {
                        return report['product_id'] ==
                            product['product_id'];
                      }).map((report) {
                        return Map<String, dynamic>.from(report);
                      }).toList();

                      return Card(
                        color: Colors.white,
                        elevation: 1,
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: const BorderSide(
                            color: Color(0xFFE8E8E8),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Product information and report button
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: const CircleAvatar(
                                  backgroundColor: Color(0xFFE8F6EB),
                                  child: Icon(
                                    Icons.shopping_basket,
                                    color: Color(0xFF38A653),
                                  ),
                                ),
                                title: Text(
                                  product['product_name'],
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text(
                                  product['brand'] ?? '',
                                ),
                                trailing: const Icon(
                                  Icons.add_circle_outline,
                                  color: Color(0xFF58B86B),
                                ),
                                onTap: () => openPriceReport(product),
                              ),

                              const Divider(),

                              // Submitted prices
                              const Text(
                                'Reported Prices',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),

                              buildPriceReports(productReports),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                );
              }),
            ],
          );
        },
      ),
    );
  }
}
