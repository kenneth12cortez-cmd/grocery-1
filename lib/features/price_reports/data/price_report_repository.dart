import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/utils/database_value_parser.dart';
import '../../stores/data/models/store_model.dart';
import '../../stores/data/models/product_model.dart';
import 'models/price_report_model.dart';

class PriceReportRepository {
  final SupabaseClient _client;

  PriceReportRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  static const _priceEntryColumns =
      'id, owner_id, product_id, store_id, price, item_count, '
      'size_per_item, measurement, total_size, unit_price, notes, '
      'recorded_at, created_at, '
      'product:products(id, name, brand, category, '
      'owner_id, created_at), store:stores(id, name, owner_id, created_at)';
  static const _productColumns =
      'id, owner_id, name, brand, category, created_at';

  Future<List<Store>> fetchStores() async {
    final ownerId = _currentUserId();
    final rows = await _client
        .from('stores')
        .select('id, name, owner_id, created_at')
        .eq('owner_id', ownerId)
        .order('id');
    return rows.map<Store>((row) => Store.fromMap(row)).toList(growable: false);
  }

  Future<List<Product>> fetchProducts() async {
    final ownerId = _currentUserId();
    final rows = await _client
        .from('products')
        .select(_productColumns)
        .eq('owner_id', ownerId)
        .order('name');
    return rows
        .map<Product>((row) => Product.fromMap(row))
        .toList(growable: false);
  }

  Future<List<ProductCategory>> fetchCategories() async {
    final rows = await _client
        .from('categories')
        .select('category_id, category_name')
        .order('category_name');
    return rows
        .map<ProductCategory>((row) => ProductCategory.fromMap(row))
        .toList(growable: false);
  }

  Future<List<PriceReport>> fetchPriceEntries({
    int? productId,
    List<int>? productIds,
    int? storeId,
  }) async {
    var query = _client
        .from('price_records')
        .select(_priceEntryColumns)
        .eq('owner_id', _currentUserId());
    if (productId != null) {
      query = query.eq('product_id', productId);
    } else if (productIds != null && productIds.isNotEmpty) {
      query = query.inFilter('product_id', productIds);
    }
    if (storeId != null) {
      query = query.eq('store_id', storeId);
    }

    final rows = await query
        .order('recorded_at', ascending: false)
        .order('created_at', ascending: false);
    return rows
        .map<PriceReport>((row) => PriceReport.fromMap(row))
        .toList(growable: false);
  }

  Future<PriceReport> addPriceEntry(PriceReport entry) async {
    final response = await _client
        .from('price_records')
        .insert(entry.toInsertMap(ownerId: _currentUserId()))
        .select(_priceEntryColumns)
        .single();
    return PriceReport.fromMap(response);
  }

  Future<PriceReport> updatePriceEntry(PriceReport entry) async {
    final id = entry.id;
    if (id == null) {
      throw ArgumentError.value(
        id,
        'entry.id',
        'An existing entry ID is required.',
      );
    }

    final ownerId = _currentUserId();
    final values = entry.toInsertMap(ownerId: ownerId)..remove('owner_id');
    final response = await _client
        .from('price_records')
        .update(values)
        .eq('id', id)
        .eq('owner_id', ownerId)
        .select(_priceEntryColumns)
        .single();
    return PriceReport.fromMap(response);
  }

  Future<void> deletePriceEntry(int id) async {
    final ownerId = _currentUserId();
    await _client
        .from('price_records')
        .delete()
        .eq('id', id)
        .eq('owner_id', ownerId);
  }

  Future<Product> findOrCreateProduct({
    required String name,
    required String brand,
    required int? categoryId,
  }) async {
    final normalizedName = name.trim();
    final normalizedBrand = brand.trim();
    if (normalizedName.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Product name cannot be empty.');
    }

    final ownerId = _currentUserId();
    final existingRows = await _client
        .from('products')
        .select(_productColumns)
        .eq('owner_id', ownerId)
        .order('id');
    final normalizedTarget = _normalizeProductName(normalizedName);
    for (final row in existingRows) {
      final product = Product.fromMap(row);
      if (_normalizeProductName(product.name) == normalizedTarget) {
        return product;
      }
    }
    if (categoryId == null) {
      throw ArgumentError.value(
        categoryId,
        'categoryId',
        'A category is required to create a product.',
      );
    }
    final categoryRow = await _client
        .from('categories')
        .select('category_name')
        .eq('category_id', categoryId)
        .single();
    final categoryName = DatabaseValueParser.string(
      categoryRow['category_name'],
    );
    if (categoryName == null || categoryName.trim().isEmpty) {
      throw StateError('The selected product category could not be found.');
    }

    final created = await _client
        .from('products')
        .insert({
          'name': normalizedName,
          'brand': normalizedBrand.isEmpty ? null : normalizedBrand,
          'category': categoryName.trim(),
          'owner_id': ownerId,
        })
        .select(_productColumns)
        .single();
    return Product.fromMap(created);
  }

  Future<Product> updateProduct({
    required int productId,
    required String name,
    required String? brand,
    required String? category,
  }) async {
    final normalizedName = name.trim();
    if (normalizedName.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Product name cannot be empty.');
    }
    final ownerId = _currentUserId();
    final response = await _client
        .from('products')
        .update({
          'name': normalizedName,
          'brand': _normalizeOptionalValue(brand),
          'category': _normalizeOptionalValue(category),
        })
        .eq('id', productId)
        .eq('owner_id', ownerId)
        .select(_productColumns)
        .single();
    return Product.fromMap(response);
  }

  Future<int> countProductPriceRecords(int productId) async {
    return await _client
        .from('price_records')
        .count()
        .eq('product_id', productId)
        .eq('owner_id', _currentUserId());
  }

  Future<void> deleteProductPriceRecords(int productId) async {
    await _client
        .from('price_records')
        .delete()
        .eq('product_id', productId)
        .eq('owner_id', _currentUserId());
  }

  Future<void> deleteProductRecord(int productId) async {
    await _client
        .from('products')
        .delete()
        .eq('id', productId)
        .eq('owner_id', _currentUserId());
  }

  String _currentUserId() {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw StateError('A signed-in user is required for price entry changes.');
    }
    return userId;
  }

  String _normalizeProductName(String value) =>
      value.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();

  String? _normalizeOptionalValue(String? value) {
    final normalized = value?.trim();
    return normalized == null || normalized.isEmpty ? null : normalized;
  }
}
