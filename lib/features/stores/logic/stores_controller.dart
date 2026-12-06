import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/models/store_model.dart';

class StoresController extends ChangeNotifier {
  final SupabaseClient _client;
  bool _disposed = false;

  StoresController({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  List<Store> stores = [];
  bool isLoading = false;
  bool isMutating = false;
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

  Future<void> loadStores() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final response = await _client.from('stores').select().order('id');

      stores = response
          .map<Store>((row) => Store.fromMap(row))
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

  List<Store> get filteredStores {
    final query = searchQuery.trim().toLowerCase();

    if (query.isEmpty) return stores;

    return stores
        .where(
          (store) =>
              store.name.toLowerCase().contains(query) ||
              (store.branch?.toLowerCase().contains(query) ?? false) ||
              (store.location?.toLowerCase().contains(query) ?? false),
        )
        .toList(growable: false);
  }

  Future<bool> addStore(String name) async {
    if (name.trim().isEmpty) {
      error = 'Store name cannot be empty.';
      notifyListeners();
      return false;
    }
    if (isMutating) return false;

    isMutating = true;
    error = null;
    notifyListeners();
    try {
      final ownerId = _client.auth.currentUser?.id;
      if (ownerId == null) {
        throw StateError('A signed-in user is required to add a store.');
      }
      await _client.from('stores').insert({
        'name': name.trim(),
        'owner_id': ownerId,
      });

      await loadStores();
      return true;
    } catch (exception) {
      error = exception.toString();
      return false;
    } finally {
      isMutating = false;
      notifyListeners();
    }
  }

  Future<bool> deleteStore(int storeId) async {
    if (isMutating) return false;

    isMutating = true;
    error = null;
    notifyListeners();
    try {
      final reports = await _client
          .from('price_records')
          .select('id')
          .eq('store_id', storeId)
          .limit(1);

      if (reports.isNotEmpty) {
        error = 'This store has price reports and cannot be deleted.';
        return false;
      }

      await _client.from('stores').delete().eq('id', storeId);

      await loadStores();
      return true;
    } catch (exception) {
      error = exception.toString();
      return false;
    } finally {
      isMutating = false;
      notifyListeners();
    }
  }
}
