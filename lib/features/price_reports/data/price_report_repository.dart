import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/utils/unit_converter.dart';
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
      'product:products(product_id, product_name, brand, category_id, '
      'owner_id, created_at, emoji), '
      'store:stores(id, name, owner_id, created_at, emoji)';
  static const _productColumns =
      'product_id, product_name, brand, category_id, owner_id, created_at, emoji';
  static const _storeColumns = 'id, name, owner_id, created_at, emoji';

  Future<List<Store>> fetchStores() async {
    final ownerId = _currentUserId();
    final rows = await _client
        .from('stores')
        .select(_storeColumns)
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
        .order('product_name');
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

  PriceReport recalculatePriceEntry({
    required PriceReport entry,
    required int storeId,
    required double price,
    required int itemCount,
    required double sizePerItem,
    required String measurement,
  }) {
    if (!price.isFinite || price <= 0) {
      throw ArgumentError.value(
        price,
        'price',
        'Price must be greater than zero.',
      );
    }
    if (itemCount < 1) {
      throw ArgumentError.value(
        itemCount,
        'itemCount',
        'Item count must be at least one.',
      );
    }
    if (!sizePerItem.isFinite || sizePerItem <= 0) {
      throw ArgumentError.value(
        sizePerItem,
        'sizePerItem',
        'Size must be greater than zero.',
      );
    }

    final calculation = const UnitConverter().calculate(
      price: price,
      itemCount: itemCount,
      sizePerItem: sizePerItem,
      unit: measurement,
    );
    final displayUnitPrice = calculation.displayUnitPrice;
    if (calculation.totalBaseSize <= 0 ||
        !calculation.totalBaseSize.isFinite ||
        calculation.pricePerBaseUnit <= 0 ||
        !calculation.pricePerBaseUnit.isFinite ||
        displayUnitPrice == null ||
        displayUnitPrice <= 0 ||
        !displayUnitPrice.isFinite) {
      throw ArgumentError.value(
        measurement,
        'measurement',
        'The measurement unit or resulting unit price is invalid.',
      );
    }

    return PriceReport(
      id: entry.id,
      ownerId: entry.ownerId,
      productId: entry.productId,
      storeId: storeId,
      price: price,
      itemCount: itemCount,
      sizePerItem: sizePerItem,
      measurement: measurement,
      totalSize: calculation.totalBaseSize,
      unitPrice: calculation.pricePerBaseUnit,
      recordedAt: entry.recordedAt,
      createdAt: entry.createdAt,
      notes: entry.notes,
      name: entry.name,
      brand: entry.brand,
      product: entry.product,
      store: entry.store,
    );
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
        .maybeSingle();
    if (response == null) {
      throw StateError(
        'Price entry was not found or is not owned by the current user.',
      );
    }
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
    String? emoji,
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
        .order('product_id');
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
    final created = await _client
        .from('products')
        .insert({
          'product_name': normalizedName,
          'brand': normalizedBrand.isEmpty ? null : normalizedBrand,
          'category_id': categoryId,
          'owner_id': ownerId,
          'emoji': _normalizeOptionalValue(emoji),
        })
        .select(_productColumns)
        .single();
    return Product.fromMap(created);
  }

  Future<Product> updateProduct({
    required int productId,
    required String name,
    required String? brand,
    required int? categoryId,
    String? emoji,
  }) async {
    final normalizedName = name.trim();
    if (normalizedName.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Product name cannot be empty.');
    }
    final ownerId = _currentUserId();
    final response = await _client
        .from('products')
        .update({
          'product_name': normalizedName,
          'brand': _normalizeOptionalValue(brand),
          'category_id': categoryId,
          'emoji': _normalizeOptionalValue(emoji),
        })
        .eq('product_id', productId)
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
        .eq('product_id', productId)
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
