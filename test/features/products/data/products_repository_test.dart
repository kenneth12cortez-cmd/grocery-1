import 'package:flutter_application_1/features/price_reports/data/price_report_repository.dart';
import 'package:flutter_application_1/features/products/data/products_repository.dart';
import 'package:flutter_application_1/features/stores/data/models/product_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('updates product fields through the price report repository', () async {
    final priceRepository = _TrackingPriceReportRepository();
    final repository = ProductsRepository(
      priceReportRepository: priceRepository,
    );

    final updated = await repository.updateProduct(
      productId: 7,
      name: 'Updated Rice',
      brand: 'New Brand',
      categoryId: 4,
      emoji: '🍚',
    );

    expect(updated.name, 'Updated Rice');
    expect(updated.brand, 'New Brand');
    expect(updated.categoryId, 4);
    expect(updated.emoji, '🍚');
    expect(priceRepository.updatedProductId, 7);
    expect(priceRepository.updatedName, 'Updated Rice');
    expect(priceRepository.updatedBrand, 'New Brand');
    expect(priceRepository.updatedCategoryId, 4);
    expect(priceRepository.updatedEmoji, '🍚');
  });

  test(
    'deletes all dependent price records before deleting the product',
    () async {
      final priceRepository = _TrackingPriceReportRepository();
      final repository = ProductsRepository(
        priceReportRepository: priceRepository,
      );

      await repository.deleteProduct(7);

      expect(priceRepository.deletionOrder, ['price_records:7', 'products:7']);
    },
  );

  test(
    'does not delete the product when dependent-record cleanup fails',
    () async {
      final priceRepository = _TrackingPriceReportRepository()
        ..failPriceRecordDeletion = true;
      final repository = ProductsRepository(
        priceReportRepository: priceRepository,
      );

      await expectLater(repository.deleteProduct(7), throwsStateError);

      expect(priceRepository.deletionOrder, ['price_records:7']);
    },
  );
}

class _TrackingPriceReportRepository extends PriceReportRepository {
  _TrackingPriceReportRepository()
    : super(client: SupabaseClient('http://localhost:54321', 'test-key'));

  int? updatedProductId;
  String? updatedName;
  String? updatedBrand;
  int? updatedCategoryId;
  String? updatedEmoji;
  bool failPriceRecordDeletion = false;
  final List<String> deletionOrder = [];

  @override
  Future<Product> updateProduct({
    required int productId,
    required String name,
    required String? brand,
    required int? categoryId,
    String? emoji,
  }) async {
    updatedProductId = productId;
    updatedName = name;
    updatedBrand = brand;
    updatedCategoryId = categoryId;
    updatedEmoji = emoji;
    return Product(
      id: productId,
      name: name,
      brand: brand,
      categoryId: categoryId,
      ownerId: 'owner',
      createdAt: DateTime(2026),
      emoji: emoji,
    );
  }

  @override
  Future<void> deleteProductPriceRecords(int productId) async {
    deletionOrder.add('price_records:$productId');
    if (failPriceRecordDeletion) {
      throw StateError('Failed to remove dependent price records.');
    }
  }

  @override
  Future<void> deleteProductRecord(int productId) async {
    deletionOrder.add('products:$productId');
  }
}
