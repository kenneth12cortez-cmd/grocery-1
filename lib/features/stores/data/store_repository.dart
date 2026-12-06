import 'package:supabase_flutter/supabase_flutter.dart';

import '../../price_reports/data/models/price_report_model.dart';
import 'models/store_model.dart';

class StoreRepository {
  final SupabaseClient _client;

  StoreRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  Future<List<Store>> fetchStores() async {
    final ownerId = _currentUserId();
    final rows = await _client
        .from('stores')
        .select('id, name, branch, location, owner_id, created_at')
        .eq('owner_id', ownerId)
        .order('id');
    return rows.map<Store>((row) => Store.fromMap(row)).toList(growable: false);
  }

  Future<Store> createStore(
    String name, {
    String? branch,
    String? location,
  }) async {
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
        .insert({
          'name': normalizedName,
          'branch': _optionalText(branch),
          'location': _optionalText(location),
          'owner_id': ownerId,
        })
        .select('id, name, branch, location, owner_id, created_at')
        .single();
    return Store.fromMap(row);
  }

  Future<Store> updateStore(
    int storeId, {
    required String name,
    String? branch,
    String? location,
  }) async {
    final normalizedName = name.trim();
    if (normalizedName.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Store name cannot be empty.');
    }
    final ownerId = _currentUserId();
    final row = await _client
        .from('stores')
        .update({
          'name': normalizedName,
          'branch': _optionalText(branch),
          'location': _optionalText(location),
        })
        .eq('id', storeId)
        .eq('owner_id', ownerId)
        .select('id, name, branch, location, owner_id, created_at')
        .single();
    return Store.fromMap(row);
  }

  Future<List<PriceReport>> fetchPriceRecords() async {
    final rows = await _client
        .from('price_records')
        .select(
          'id, owner_id, product_id, store_id, price, item_count, '
          'size_per_item, measurement, total_size, unit_price, recorded_at, '
          'created_at',
        )
        .eq('owner_id', _currentUserId())
        .order('recorded_at', ascending: false)
        .order('created_at', ascending: false);
    return rows
        .map<PriceReport>((row) => PriceReport.fromMap(row))
        .toList(growable: false);
  }

  Future<int> countPriceRecords(int storeId) async {
    final ownerId = _currentUserId();
    final reports = await _client
        .from('price_records')
        .select('id')
        .eq('store_id', storeId)
        .eq('owner_id', ownerId);
    return reports.length;
  }

  Future<void> deleteStore(int storeId) async {
    final ownerId = _currentUserId();
    await _client
        .from('price_records')
        .delete()
        .eq('store_id', storeId)
        .eq('owner_id', ownerId);
    await _client
        .from('stores')
        .delete()
        .eq('id', storeId)
        .eq('owner_id', ownerId);
  }

  String? _optionalText(String? value) {
    final normalized = value?.trim();
    return normalized == null || normalized.isEmpty ? null : normalized;
  }

  String _currentUserId() {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw StateError('A signed-in user is required for store changes.');
    }
    return userId;
  }
}
