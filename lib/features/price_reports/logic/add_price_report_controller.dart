import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/utils/validators.dart';

class AddPriceReportController extends ChangeNotifier {
  final int storeId;
  final int productId;
  final SupabaseClient _client;
  bool _disposed = false;

  AddPriceReportController({
    required this.storeId,
    required this.productId,
    SupabaseClient? client,
  }) : _client = client ?? Supabase.instance.client;

  bool isSubmitting = false;
  String? message;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<bool> submitReport({
    required String priceText,
    required String notes,
  }) async {
    final validationError = Validators.price(priceText);
    if (validationError != null) {
      message = validationError;
      notifyListeners();
      return false;
    }

    final user = _client.auth.currentUser;
    if (user == null) {
      message = 'Please log in before submitting a report.';
      notifyListeners();
      return false;
    }

    final price = double.parse(priceText);
    isSubmitting = true;
    message = null;
    notifyListeners();

    try {
      await _client.from('price_records').insert({
        'owner_id': user.id,
        'product_id': productId,
        'store_id': storeId,
        'price': price,
        'item_count': 1,
        'size_per_item': 1,
        'measurement': 'pcs',
        'total_size': 1,
        'unit_price': price,
        'created_at': DateTime.now().toIso8601String().split('T').first,
        'notes': notes.trim().isEmpty ? null : notes.trim(),
      });

      message = 'Price report submitted successfully!';
      return true;
    } catch (error) {
      message = 'Failed to submit report: $error';
      return false;
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }
}
