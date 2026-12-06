import 'package:flutter/foundation.dart';

import '../../price_reports/data/models/price_report_model.dart';
import '../../price_reports/data/price_report_repository.dart';
import '../data/models/product_model.dart';
import '../data/models/store_model.dart';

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
  List<Store> stores = [];
  List<PriceReport> reports = [];
  Map<int, List<PriceReport>> comparisonReportsByProductId = {};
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
      reports = await _repository.fetchPriceEntries(storeId: storeId);
      stores = await _repository.fetchStores();
      final productsById = <int, Product>{};
      for (final report in reports) {
        final product = report.product;
        if (product != null) {
          productsById.putIfAbsent(product.id, () => product);
        }
      }
      products = productsById.values.toList(growable: false);
      final productIds = productsById.keys.toList(growable: false);
      final allReports = productIds.isEmpty
          ? <PriceReport>[]
          : await _repository.fetchPriceEntries(productIds: productIds);
      comparisonReportsByProductId = {};
      for (final report in allReports) {
        comparisonReportsByProductId
            .putIfAbsent(report.productId, () => [])
            .add(report);
      }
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
    final category = product.category?.trim();
    return category == null || category.isEmpty ? 'Uncategorized' : category;
  }

  List<Product> productsForCategory(String? categoryName) {
    return filteredProducts
        .where((product) {
          final productCategory = product.category?.trim();
          return categoryName == null
              ? productCategory == null || productCategory.isEmpty
              : productCategory == categoryName;
        })
        .toList(growable: false);
  }

  List<PriceReport> reportsForProduct(int productId) {
    return reports
        .where((report) => report.productId == productId)
        .toList(growable: false);
  }

  List<PriceReport> comparisonReportsForProduct(int productId) {
    final seenStoreIds = <int>{};
    return (comparisonReportsByProductId[productId] ?? const <PriceReport>[])
        .where((report) => seenStoreIds.add(report.storeId))
        .toList(growable: false);
  }

  String storeNameForId(int id) {
    for (final store in stores) {
      if (store.id == id) return store.name;
    }
    return 'Store $id';
  }
}
