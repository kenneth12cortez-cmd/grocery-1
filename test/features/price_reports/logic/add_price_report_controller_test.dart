import 'package:flutter_application_1/features/price_reports/data/models/price_report_model.dart';
import 'package:flutter_application_1/features/price_reports/data/price_report_repository.dart';
import 'package:flutter_application_1/features/price_reports/logic/add_price_report_controller.dart';
import 'package:flutter_application_1/features/stores/data/models/product_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('defaults legacy measurements to grams for the form', () {
    final legacyEntry = PriceReport(
      productId: 1,
      price: 20,
      measurement: 'pcs',
    );
    final controller = AddPriceReportController(
      existingEntry: legacyEntry,
      repository: PriceReportRepository(
        client: SupabaseClient('http://localhost:54321', 'test-key'),
      ),
    );
    addTearDown(controller.dispose);

    expect(controller.measurement, 'g');
    controller.setMeasurement('pcs');
    expect(controller.measurement, 'g');
  });

  test('whole-pack size stores count and implied size per item', () async {
    final repository = _CapturingPriceReportRepository();
    final controller = AddPriceReportController(
      storeId: 1,
      productName: 'Bulk snack',
      categoryId: 1,
      price: '120',
      itemCount: '70',
      sizePerItem: '500',
      totalPackMode: true,
      repository: repository,
    );
    addTearDown(controller.dispose);

    expect(controller.itemCountText, '70');
    expect(controller.unitPricePreview.totalBaseSize, 500);
    expect(controller.unitPricePreview.displayUnitPrice, 24);
    expect(
      await controller.submitReport(
        priceText: '120',
        notes: '',
        itemCountText: '70',
        sizePerItemText: '500',
        totalPackMode: true,
      ),
      isTrue,
    );

    expect(repository.savedEntry?.itemCount, 70);
    expect(repository.savedEntry?.sizePerItem, closeTo(500 / 70, 0.0001));
    expect(repository.savedEntry?.totalSize, 500);
    expect(repository.savedEntry?.unitPrice, closeTo(120 / 500, 0.0001));
  });

  test('editing entries hydrate count and per-item size in per-item mode', () {
    final oneItem = PriceReport(
      productId: 1,
      price: 20,
      itemCount: 1,
      sizePerItem: 500,
    );
    final multiItem = PriceReport(
      productId: 1,
      price: 20,
      itemCount: 4,
      sizePerItem: 125,
      measurement: 'ml',
    );
    final totalController = AddPriceReportController(
      existingEntry: oneItem,
      repository: PriceReportRepository(
        client: SupabaseClient('http://localhost:54321', 'test-key'),
      ),
    );
    final perPackController = AddPriceReportController(
      existingEntry: multiItem,
      repository: PriceReportRepository(
        client: SupabaseClient('http://localhost:54321', 'test-key'),
      ),
    );
    addTearDown(totalController.dispose);
    addTearDown(perPackController.dispose);

    expect(totalController.totalPackMode, isFalse);
    expect(totalController.itemCountText, '1');
    expect(perPackController.totalPackMode, isFalse);
    expect(perPackController.itemCountText, '4');
    expect(perPackController.sizePerItemText, '125.0');
    expect(perPackController.measurement, 'ml');
  });
}

class _CapturingPriceReportRepository extends PriceReportRepository {
  _CapturingPriceReportRepository()
    : super(client: SupabaseClient('http://localhost:54321', 'test-key'));

  PriceReport? savedEntry;

  @override
  Future<Product> findOrCreateProduct({
    required String name,
    required String brand,
    required int categoryId,
  }) async => Product(
    id: 10,
    name: name,
    brand: brand,
    categoryId: categoryId,
    storeId: null,
    ownerId: 'owner',
    createdAt: DateTime(2026),
  );

  @override
  Future<PriceReport> addPriceEntry(PriceReport entry) async {
    savedEntry = entry;
    return entry;
  }
}
