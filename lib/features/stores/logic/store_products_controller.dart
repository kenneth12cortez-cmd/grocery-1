import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../price_reports/data/models/price_report_model.dart';
import '../data/models/product_model.dart';

class StoreProductsController extends ChangeNotifier {
  final int storeId;
  final SupabaseClient _client;
  bool _disposed = false;

  StoreProductsController({
    required this.storeId,
    SupabaseClient? client,
  }) : _client = client ?? Supabase.instance.client;

  List<ProductCategory> categories = [];
  List<Product> products = [];
  List<PriceReport> reports = [];
  bool isLoading = false;
  String? error;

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
          .select('product_id, product_name, brand, category_id')
          .order('category_id')
          .order('product_id');
      final reportRows = await _client
          .from('price_records')
          .select('product_id, price, notes, created_at')
          .eq('store_id', storeId)
          .order('created_at', ascending: false);

      categories = categoryRows
          .map<ProductCategory>((row) => ProductCategory.fromJson(row))
          .toList(growable: false);
      products = productRows
          .map<Product>((row) => Product.fromJson(row))
          .toList(growable: false);
      reports = reportRows
          .map<PriceReport>((row) => PriceReport.fromJson(row))
          .toList(growable: false);
    } catch (exception) {
      error = exception.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  List<Product> productsForCategory(int categoryId) {
    return products
        .where((product) => product.categoryId == categoryId)
        .toList(growable: false);
  }

  List<PriceReport> reportsForProduct(int productId) {
    return reports
        .where((report) => report.productId == productId)
        .toList(growable: false);
  }
}
