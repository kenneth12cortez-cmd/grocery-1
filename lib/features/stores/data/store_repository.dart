import 'package:supabase_flutter/supabase_flutter.dart';

import 'models/store_model.dart';

class StoreRepository {
  final SupabaseClient _client;

  StoreRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  Future<List<Store>> fetchStores() async {
    final ownerId = _currentUserId();
    final rows = await _client
        .from('stores')
        .select()
        .eq('owner_id', ownerId)
        .order('id');
    return rows.map<Store>((row) => Store.fromMap(row)).toList(growable: false);
  }

  Future<Store> createStore(String name) async {
    final normalizedName = name.trim();
    if (normalizedName.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Store name cannot be empty.');
    }

    final ownerId = _client.auth.currentUser?.id;
    if (ownerId == null) {
      throw StateError('A signed-in user is required to add a store.');
    }

    final row = await _client
        .from('stores')
        .insert({'name': normalizedName, 'owner_id': ownerId})
        .select('id, name, owner_id, created_at')
        .single();
    return Store.fromMap(row);
  }

  Future<void> deleteStore(int storeId) async {
    final ownerId = _currentUserId();
    final reports = await _client
        .from('price_records')
        .select('id')
        .eq('store_id', storeId)
        .eq('owner_id', ownerId)
        .limit(1);

    if (reports.isNotEmpty) {
      throw StateError('This store has price reports and cannot be deleted.');
    }

    await _client
        .from('stores')
        .delete()
        .eq('id', storeId)
        .eq('owner_id', ownerId);
  }

  String _currentUserId() {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw StateError('A signed-in user is required for store changes.');
    }
    return userId;
  }
}
