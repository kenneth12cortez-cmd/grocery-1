import 'package:flutter/foundation.dart';

import '../data/store_repository.dart';
import '../data/models/store_model.dart';

class StoresController extends ChangeNotifier {
  final StoreRepository _repository;
  bool _disposed = false;

  StoresController({StoreRepository? repository})
    : _repository = repository ?? StoreRepository();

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
      stores = await _repository.fetchStores();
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
      final store = await _repository.createStore(name.trim());
      stores = [...stores, store]
        ..sort((first, second) => first.id.compareTo(second.id));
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
      await _repository.deleteStore(storeId);
      stores = stores.where((store) => store.id != storeId).toList();
      return true;
    } catch (exception) {
      error = exception is StateError
          ? exception.message
          : exception.toString();
      return false;
    } finally {
      isMutating = false;
      notifyListeners();
    }
  }
}
