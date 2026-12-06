import 'package:flutter_application_1/features/stores/data/models/store_model.dart';
import 'package:flutter_application_1/features/price_reports/data/models/price_report_model.dart';
import 'package:flutter_application_1/features/stores/data/store_repository.dart';
import 'package:flutter_application_1/features/stores/logic/stores_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('validates store names before calling the repository', () async {
    final repository = _FakeStoreRepository();
    final controller = StoresController(repository: repository);
    addTearDown(controller.dispose);

    expect(await controller.addStore('   '), isFalse);
    expect(controller.error, 'Store name cannot be empty.');
    expect(repository.createCalls, 0);
  });

  test(
    'adds the returned store and exposes repository failures safely',
    () async {
      final repository = _FakeStoreRepository();
      final controller = StoresController(repository: repository);
      addTearDown(controller.dispose);

      expect(await controller.addStore('  Market  '), isTrue);
      expect(repository.createdName, 'Market');
      expect(controller.stores.single.id, 12);

      repository.createError = Exception('database unavailable');
      expect(await controller.addStore('Another Market'), isFalse);
      expect(controller.error, contains('database unavailable'));
      expect(controller.stores, hasLength(1));
    },
  );

  test(
    'summarizes tracked products and current best prices per store',
    () async {
      final repository = _FakeStoreRepository()
        ..storesToReturn = [_store(1, 'Market'), _store(2, 'Value Shop')]
        ..reportsToReturn = [
          _report(id: 1, productId: 7, storeId: 1, price: 4, day: 1),
          _report(id: 2, productId: 7, storeId: 1, price: 2, day: 2),
          _report(id: 3, productId: 7, storeId: 2, price: 3, day: 2),
          _report(id: 4, productId: 8, storeId: 1, price: 1, day: 2),
        ];
      final controller = StoresController(repository: repository);
      addTearDown(controller.dispose);

      await controller.loadStores();

      expect(controller.summaryForStore(1).trackedProductCount, 2);
      expect(controller.summaryForStore(1).bestPriceCount, 2);
      expect(
        controller.summaryForStore(1).latestLoggedAt,
        DateTime(2026, 1, 2),
      );
      expect(controller.summaryForStore(2).trackedProductCount, 1);
      expect(controller.summaryForStore(2).bestPriceCount, 0);
    },
  );

  test('updates and deletes a store through the repository', () async {
    final repository = _FakeStoreRepository()
      ..storesToReturn = [_store(12, 'Market')];
    final controller = StoresController(repository: repository);
    addTearDown(controller.dispose);
    await controller.loadStores();

    expect(
      await controller.updateStore(
        12,
        name: 'New Market',
        branch: 'Downtown',
        location: 'Main Street',
      ),
      isTrue,
    );
    expect(controller.stores.single.name, 'New Market');
    expect(controller.stores.single.branch, 'Downtown');

    expect(await controller.priceRecordCount(12), 3);
    expect(await controller.deleteStore(12), isTrue);
    expect(repository.deletedStoreId, 12);
    expect(controller.stores, isEmpty);
  });
}

class _FakeStoreRepository extends StoreRepository {
  _FakeStoreRepository()
    : super(client: SupabaseClient('http://localhost:54321', 'test-key'));

  int createCalls = 0;
  String? createdName;
  Object? createError;
  List<Store> storesToReturn = [];
  List<PriceReport> reportsToReturn = [];
  int? deletedStoreId;

  @override
  Future<List<Store>> fetchStores() async => storesToReturn;

  @override
  Future<List<PriceReport>> fetchPriceRecords() async => reportsToReturn;

  @override
  Future<int> countPriceRecords(int storeId) async => 3;

  @override
  Future<Store> createStore(
    String name, {
    String? branch,
    String? location,
  }) async {
    createCalls++;
    createdName = name;
    if (createError case final error?) throw error;
    return Store(
      id: 12,
      name: name,
      branch: branch,
      location: location,
      ownerId: 'owner',
      createdAt: DateTime(2026),
    );
  }

  @override
  Future<Store> updateStore(
    int storeId, {
    required String name,
    String? branch,
    String? location,
  }) async => Store(
    id: storeId,
    name: name,
    branch: branch,
    location: location,
    ownerId: 'owner',
    createdAt: DateTime(2026),
  );

  @override
  Future<void> deleteStore(int storeId) async {
    deletedStoreId = storeId;
  }
}

Store _store(int id, String name) =>
    Store(id: id, name: name, ownerId: 'owner', createdAt: DateTime(2026));

PriceReport _report({
  required int id,
  required int productId,
  required int storeId,
  required double price,
  required int day,
}) => PriceReport(
  id: id,
  productId: productId,
  storeId: storeId,
  price: price,
  sizePerItem: 100,
  measurement: 'g',
  recordedAt: DateTime(2026, 1, day),
);
