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
  String? error;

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
      final response = await _client
          .from('stores')
          .select('id, name, owner_id, created_at')
          .order('id');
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
}
