import 'package:flutter/foundation.dart';

import '../../price_reports/data/models/price_report_model.dart';
import '../../price_reports/data/price_report_repository.dart';
import '../data/models/product_model.dart';

class StoreProductsController extends ChangeNotifier {
  final int storeId;
  final PriceReportRepository _repository;
  bool _disposed = false;

  StoreProductsController({
    required this.storeId,
    PriceReportRepository? repository,
  }) : _repository = repository ?? PriceReportRepository();

  List<ProductCategory> categories = [];
  List<Product> products = [];
  List<PriceReport> reports = [];
  bool isLoading = false;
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
      categories = await _repository.fetchCategories();
      final allProducts = await _repository.fetchProducts();
      reports = await _repository.fetchPriceEntries(storeId: storeId);
      final reportedProductIds = reports
          .map((report) => report.productId)
          .toSet();
      products = allProducts
          .where((product) => reportedProductIds.contains(product.id))
          .toList(growable: false);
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
