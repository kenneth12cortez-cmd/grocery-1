import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../price_reports/data/models/price_report_model.dart';
import '../data/models/product_model.dart';

class StoreProductsController extends ChangeNotifier {
  final int storeId;
  final SupabaseClient _client;
  bool _disposed = false;

  StoreProductsController({required this.storeId, SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  List<ProductCategory> categories = [];
  List<Product> products = [];
  List<PriceReport> reports = [];
  bool isLoading = false;
  bool isMutating = false;
  String? error;
  String searchQuery = '';

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> loadProducts() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final categoryRows = await _client
          .from('categories')
          .select('category_id, category_name')
          .order('category_id');

      final productRows = await _client
          .from('products')
          .select(
            'product_id, product_name, brand, category_id, store_id, owner_id, created_at',
          )
          .eq('store_id', storeId)
          .order('category_id')
          .order('product_id');

      final reportRows = await _client
          .from('price_records')
          .select(
            'id, owner_id, product_id, store_id, price, item_count, '
            'size_per_item, measurement, total_size, unit_price, notes, '
            'recorded_at, created_at',
          )
          .eq('store_id', storeId)
          .order('recorded_at', ascending: false)
          .order('created_at', ascending: false);

      categories = categoryRows
          .map<ProductCategory>((row) => ProductCategory.fromMap(row))
          .toList(growable: false);

      products = productRows
          .map<Product>((row) => Product.fromMap(row))
          .toList(growable: false);

      reports = reportRows
          .map<PriceReport>((row) => PriceReport.fromMap(row))
          .toList(growable: false);
      reports.sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
    } catch (exception) {
      error = exception.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void setSearchQuery(String query) {
    searchQuery = query;
    notifyListeners();
  }

  List<Product> get filteredProducts {
    final query = searchQuery.trim().toLowerCase();

    if (query.isEmpty) return products;

    return products
        .where((product) {
          return product.name.toLowerCase().contains(query) ||
              (product.brand?.toLowerCase().contains(query) ?? false) ||
              categoryNameForProduct(product).toLowerCase().contains(query);
        })
        .toList(growable: false);
  }

  String categoryNameForProduct(Product product) {
    for (final category in categories) {
      if (category.id == product.categoryId) return category.name;
    }
    return 'Uncategorized';
  }

  Future<bool> addProduct({
    required String name,
    required String brand,
    required int categoryId,
  }) async {
    if (name.trim().isEmpty) {
      error = 'Product name cannot be empty.';
      notifyListeners();
      return false;
    }
    if (isMutating) return false;

    isMutating = true;
    error = null;
    notifyListeners();
    try {
      final ownerId = _client.auth.currentUser?.id;
      if (ownerId == null) {
        throw StateError('A signed-in user is required to add a product.');
      }
      await _client.from('products').insert({
        'product_name': name.trim(),
        'brand': brand.trim().isEmpty ? null : brand.trim(),
        'category_id': categoryId,
        'store_id': storeId,
        'owner_id': ownerId,
      });

      await loadProducts();
      return true;
    } catch (exception) {
      error = exception.toString();
      return false;
    } finally {
      isMutating = false;
      notifyListeners();
    }
  }

  Future<bool> deleteProduct(int productId) async {
    if (isMutating) return false;
    if (reportsForProduct(productId).isNotEmpty) {
      error = 'This product has price reports and cannot be deleted.';
      notifyListeners();
      return false;
    }

    isMutating = true;
    error = null;
    notifyListeners();
    try {
      await _client
          .from('products')
          .delete()
          .eq('product_id', productId)
          .eq('store_id', storeId);

      await loadProducts();
      return true;
    } catch (exception) {
      error = exception.toString();
      return false;
    } finally {
      isMutating = false;
      notifyListeners();
    }
  }

  List<Product> productsForCategory(int? categoryId) {
    return filteredProducts
        .where((product) => product.categoryId == categoryId)
        .toList(growable: false);
  }

  List<PriceReport> reportsForProduct(int productId) {
    return reports
        .where((report) => report.productId == productId)
        .toList(growable: false);
  }
}
