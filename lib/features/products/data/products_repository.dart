import '../../price_reports/data/models/price_report_model.dart';
import '../../price_reports/data/price_report_repository.dart';
import '../../stores/data/models/product_model.dart';
import '../../stores/data/models/store_model.dart';

class ProductsRepository {
  final PriceReportRepository _priceReportRepository;

  ProductsRepository({PriceReportRepository? priceReportRepository})
    : _priceReportRepository = priceReportRepository ?? PriceReportRepository();

  Future<List<Product>> fetchProducts() =>
      _priceReportRepository.fetchProducts();

  Future<List<ProductCategory>> fetchCategories() =>
      _priceReportRepository.fetchCategories();

  Future<List<Store>> fetchStores() => _priceReportRepository.fetchStores();

  Future<List<PriceReport>> fetchPriceRecords({int? productId}) =>
      _priceReportRepository.fetchPriceEntries(productId: productId);

  Future<Product> updateProduct({
    required int productId,
    required String name,
    required String? brand,
    required int? categoryId,
  }) => _priceReportRepository.updateProduct(
    productId: productId,
    name: name,
    brand: brand,
    categoryId: categoryId,
  );

  Future<int> countProductPriceRecords(int productId) =>
      _priceReportRepository.countProductPriceRecords(productId);

  Future<void> deleteProduct(int productId) async {
    await _priceReportRepository.deleteProductPriceRecords(productId);
    await _priceReportRepository.deleteProductRecord(productId);
  }
}
