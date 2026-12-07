import 'package:flutter_application_1/features/price_reports/data/models/price_report_model.dart';
import 'package:flutter_application_1/features/price_reports/data/price_report_repository.dart';
import 'package:flutter_application_1/features/price_reports/logic/add_price_report_controller.dart';
import 'package:flutter_application_1/features/stores/data/models/product_model.dart';
import 'package:flutter_application_1/features/stores/data/models/store_model.dart';
import 'package:flutter_application_1/features/stores/data/store_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('defaults legacy measurements to grams for the form', () {
    final legacyEntry = PriceReport(
      productId: 1,
      storeId: 1,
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
    controller.stores.add(
      Store(id: 1, name: 'Market', ownerId: 'owner', createdAt: DateTime(2026)),
    );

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

  test('requires a store before saving a price entry', () async {
    final repository = _CapturingPriceReportRepository();
    final controller = AddPriceReportController(
      productId: 10,
      repository: repository,
    );
    addTearDown(controller.dispose);

    expect(await controller.submitReport(priceText: '20', notes: ''), isFalse);
    expect(controller.message, 'Select a store.');
    expect(repository.savedEntry, isNull);
  });

  test(
    'rejects a preselected store that is not in the user store list',
    () async {
      final controller = AddPriceReportController(
        storeId: 99,
        productId: 10,
        repository: _CapturingPriceReportRepository(),
      );
      addTearDown(controller.dispose);

      expect(
        await controller.submitReport(priceText: '20', notes: ''),
        isFalse,
      );
      expect(controller.message, 'Select a store.');
    },
  );

  test('inline store creation selects the new store', () async {
    final controller = AddPriceReportController(
      storeRepository: _CapturingStoreRepository(),
      repository: _CapturingPriceReportRepository(),
    );
    addTearDown(controller.dispose);

    final store = await controller.createStore('Market');

    expect(store?.id, 12);
    expect(controller.stores.single.name, 'Market');
    expect(controller.selectedStoreId, 12);
  });

  test(
    'missing auth session is reported without throwing from submission',
    () async {
      final controller = AddPriceReportController(
        storeId: 1,
        productId: 10,
        repository: PriceReportRepository(
          client: SupabaseClient('http://localhost:54321', 'test-key'),
        ),
      );
      addTearDown(controller.dispose);
      controller.stores.add(
        Store(
          id: 1,
          name: 'Market',
          ownerId: 'owner',
          createdAt: DateTime(2026),
        ),
      );

      expect(
        await controller.submitReport(priceText: '20', notes: ''),
        isFalse,
      );
      expect(controller.message, contains('signed-in user is required'));
    },
  );

  test('editing entries hydrate count and per-item size in per-item mode', () {
    final oneItem = PriceReport(
      productId: 1,
      storeId: 1,
      price: 20,
      itemCount: 1,
      sizePerItem: 500,
    );
    final multiItem = PriceReport(
      productId: 1,
      storeId: 1,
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

class _CapturingStoreRepository extends StoreRepository {
  _CapturingStoreRepository()
    : super(client: SupabaseClient('http://localhost:54321', 'test-key'));

  @override
  Future<Store> createStore(String name, {String? emoji}) async => Store(
    id: 12,
    name: name,
    ownerId: 'owner',
    createdAt: DateTime(2026),
    emoji: emoji,
  );
}

class _CapturingPriceReportRepository extends PriceReportRepository {
  _CapturingPriceReportRepository()
    : super(client: SupabaseClient('http://localhost:54321', 'test-key'));

  PriceReport? savedEntry;

  @override
  Future<Product> findOrCreateProduct({
    required String name,
    required String brand,
    required int? categoryId,
    String? emoji,
  }) async => Product(
    id: 10,
    name: name,
    brand: brand,
    categoryId: categoryId,
    ownerId: 'owner',
    createdAt: DateTime(2026),
    emoji: emoji,
  );

  @override
  Future<PriceReport> addPriceEntry(PriceReport entry) async {
    savedEntry = entry;
    return entry;
  }
}
