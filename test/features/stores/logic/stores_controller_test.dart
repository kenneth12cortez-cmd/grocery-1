import 'package:flutter_application_1/features/stores/data/models/store_model.dart';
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
}

class _FakeStoreRepository extends StoreRepository {
  _FakeStoreRepository()
    : super(client: SupabaseClient('http://localhost:54321', 'test-key'));

  int createCalls = 0;
  String? createdName;
  Object? createError;

  @override
  Future<Store> createStore(String name) async {
    createCalls++;
    createdName = name;
    if (createError case final error?) throw error;
    return Store(
      id: 12,
      name: name,
      ownerId: 'owner',
      createdAt: DateTime(2026),
    );
  }
}
