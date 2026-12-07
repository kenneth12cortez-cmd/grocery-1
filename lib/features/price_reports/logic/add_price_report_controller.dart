import 'package:flutter/foundation.dart';

import '../../../core/utils/unit_converter.dart';
import '../../../core/utils/validators.dart';
import '../data/models/price_report_model.dart';
import '../data/price_report_repository.dart';
import '../../stores/data/models/product_model.dart';
import '../../stores/data/models/store_model.dart';
import '../../stores/data/store_repository.dart';

String _toSelectableMeasurement(String value) {
  switch (value) {
    case 'g':
    case 'kg':
    case 'oz':
    case 'lb':
    case 'ml':
    case 'L':
    case 'fl oz':
      return value;
    default:
      return 'g';
  }
}

class AddPriceReportController extends ChangeNotifier {
  final PriceReportRepository _repository;
  final StoreRepository? _storeRepository;
  final UnitConverter _unitConverter;
  final PriceReport? existingEntry;
  bool _disposed = false;

  AddPriceReportController({
    int? storeId,
    int? productId,
    String? price,
    String? itemCount,
    String? sizePerItem,
    bool? totalPackMode,
    String? measurement,
    String? productName,
    String? brand,
    this.emoji,
    String? notes,
    int? categoryId,
    this.existingEntry,
    PriceReportRepository? repository,
    this._storeRepository,
    this._unitConverter = const UnitConverter(),
  }) : _repository = repository ?? PriceReportRepository(),
       selectedStoreId = storeId ?? existingEntry?.storeId,
       selectedProductId = productId ?? existingEntry?.productId,
       priceText = price ?? existingEntry?.price.toString() ?? '',
       itemCountText = itemCount ?? existingEntry?.itemCount.toString() ?? '1',
       totalPackMode = totalPackMode ?? false,
       sizePerItemText =
           sizePerItem ?? existingEntry?.sizePerItem.toString() ?? '1',
       measurement = _toSelectableMeasurement(
         measurement ?? existingEntry?.measurement ?? 'g',
       ),
       productName = productName ?? existingEntry?.name ?? '',
       brand = brand ?? existingEntry?.brand ?? '',
       notesText = notes ?? existingEntry?.notes ?? '',
       recordedAt = existingEntry?.recordedAt ?? DateTime.now(),
       selectedCategoryId = categoryId;

  final List<Store> stores = [];
  final List<Product> products = [];
  final List<ProductCategory> categories = [];
  int? selectedStoreId;
  int? selectedProductId;
  int? selectedCategoryId;
  String priceText;
  String itemCountText;
  String sizePerItemText;
  bool totalPackMode;
  String measurement;
  String productName;
  String brand;
  String? emoji;
  String notesText;
  DateTime recordedAt;
  bool isSubmitting = false;
  bool isCreatingStore = false;
  bool isLoading = false;
  String? message;
  String? optionsError;

  bool get isSaving => isSubmitting;
  bool get isEditing => existingEntry != null;
  bool get isNewProduct => selectedProductId == null;

  UnitCalculationResult get unitPricePreview {
    final itemCount = int.tryParse(itemCountText.trim()) ?? 0;
    final sizeInput = double.tryParse(sizePerItemText.trim()) ?? 0;
    return _unitConverter.calculate(
      price: double.tryParse(priceText.trim()) ?? 0,
      itemCount: itemCount,
      sizePerItem: _sizePerItemForCalculation(itemCount, sizeInput),
      unit: measurement,
    );
  }

  double _sizePerItemForCalculation(int itemCount, double sizeInput) {
    if (!totalPackMode) return sizeInput;
    return itemCount > 0 ? sizeInput / itemCount : 0;
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void setPriceText(String value) {
    priceText = value;
    notifyListeners();
  }

  void setSelectedStoreId(int? value) {
    selectedStoreId = value;
    notifyListeners();
  }

  void setSelectedProductId(int? value) {
    selectedProductId = value;
    if (value != null) {
      for (final product in products) {
        if (product.id == value) {
          productName = product.name;
          brand = product.brand ?? '';
          emoji = product.emoji;
          break;
        }
      }
    } else {
      productName = '';
      brand = '';
      emoji = null;
    }
    notifyListeners();
  }

  void setSelectedCategoryId(int? value) {
    selectedCategoryId = value;
    notifyListeners();
  }

  void setProductName(String value) {
    productName = value;
    notifyListeners();
  }

  void setBrand(String value) {
    brand = value;
    notifyListeners();
  }

  void setProductEmoji(String? value) {
    emoji = value;
    notifyListeners();
  }

  void setRecordedAt(DateTime value) {
    recordedAt = value;
    notifyListeners();
  }

  void setItemCountText(String value) {
    itemCountText = value;
    notifyListeners();
  }

  void setSizePerItemText(String value) {
    sizePerItemText = value;
    notifyListeners();
  }

  void setTotalPackMode(bool value) {
    totalPackMode = value;
    notifyListeners();
  }

  void setMeasurement(String value) {
    measurement = _toSelectableMeasurement(value);
    notifyListeners();
  }

  void setNotesText(String value) {
    notesText = value;
    notifyListeners();
  }

  Future<void> loadFormOptions() async {
    isLoading = true;
    optionsError = null;
    notifyListeners();
    try {
      stores
        ..clear()
        ..addAll(await _repository.fetchStores());
      products
        ..clear()
        ..addAll(await _repository.fetchProducts());
      categories
        ..clear()
        ..addAll(await _repository.fetchCategories());
      if (selectedCategoryId == null && categories.isNotEmpty) {
        selectedCategoryId = categories.first.id;
      }
    } catch (error) {
      optionsError = 'Failed to load stores and products: $error';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<Store?> createStore(String name, {String? emoji}) async {
    if (isCreatingStore) return null;
    isCreatingStore = true;
    message = null;
    notifyListeners();
    try {
      final store = await (_storeRepository ?? StoreRepository()).createStore(
        name,
        emoji: emoji,
      );
      if (!stores.any((existing) => existing.id == store.id)) {
        stores.add(store);
      }
      selectedStoreId = store.id;
      message = 'Store added successfully.';
      return store;
    } catch (error) {
      message = 'Failed to add store: $error';
      return null;
    } finally {
      isCreatingStore = false;
      notifyListeners();
    }
  }

  Future<bool> submitReport({
    required String priceText,
    required String notes,
    String itemCountText = '1',
    String sizePerItemText = '1',
    String measurement = 'g',
    bool totalPackMode = false,
  }) async {
    final selectedMeasurement = _toSelectableMeasurement(measurement);
    final validationError = Validators.price(priceText);
    final itemCount = int.tryParse(itemCountText.trim());
    final sizeInput = double.tryParse(sizePerItemText.trim());
    if (validationError != null) {
      message = validationError;
      notifyListeners();
      return false;
    }
    if (itemCount == null || itemCount <= 0) {
      message = 'Item count must be greater than zero.';
      notifyListeners();
      return false;
    }
    if (sizeInput == null || !sizeInput.isFinite || sizeInput <= 0) {
      message = 'Size must be greater than zero.';
      notifyListeners();
      return false;
    }

    final storeId = selectedStoreId;
    if (storeId == null || !stores.any((store) => store.id == storeId)) {
      message = 'Select a store.';
      notifyListeners();
      return false;
    }
    if (isNewProduct && productName.trim().isEmpty) {
      message = 'Enter a product name.';
      notifyListeners();
      return false;
    }
    final price = double.parse(priceText.trim());
    final sizePerItem = _sizePerItemForCalculation(itemCount, sizeInput);
    final calculation = _unitConverter.calculate(
      price: price,
      itemCount: itemCount,
      sizePerItem: sizePerItem,
      unit: selectedMeasurement,
    );
    if (calculation.totalBaseSize <= 0) {
      message = 'Select a supported measurement unit.';
      notifyListeners();
      return false;
    }

    this.priceText = priceText;
    this.itemCountText = itemCount.toString();
    this.sizePerItemText = sizePerItemText;
    this.totalPackMode = totalPackMode;
    this.measurement = selectedMeasurement;
    notesText = notes;
    isSubmitting = true;
    message = null;
    notifyListeners();

    try {
      var productId = selectedProductId;
      if (productId == null) {
        final product = await _repository.findOrCreateProduct(
          name: productName,
          brand: brand,
          categoryId: selectedCategoryId,
          emoji: emoji,
        );
        productId = product.id;
        selectedProductId = productId;
      }

      final entry = PriceReport(
        id: existingEntry?.id,
        ownerId: existingEntry?.ownerId ?? '',
        productId: productId,
        storeId: storeId,
        price: price,
        itemCount: itemCount,
        sizePerItem: sizePerItem,
        measurement: selectedMeasurement,
        totalSize: calculation.totalBaseSize,
        recordedAt: recordedAt,
        notes: notes.trim().isEmpty ? null : notes.trim(),
        name: productName,
        brand: brand,
      );
      if (isEditing) {
        await _repository.updatePriceEntry(entry);
        message = 'Price entry updated successfully.';
      } else {
        await _repository.addPriceEntry(entry);
        message = 'Price report submitted successfully!';
      }
      return true;
    } catch (error) {
      message = 'Failed to submit report: $error';
      return false;
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }

  Future<List<PriceReport>> fetchPriceEntries({
    int? productId,
    int? storeId,
  }) async {
    isLoading = true;
    message = null;
    notifyListeners();
    try {
      return await _repository.fetchPriceEntries(
        productId: productId,
        storeId: storeId,
      );
    } catch (error) {
      message = 'Failed to load price entries: $error';
      rethrow;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updatePriceEntry(PriceReport entry) async {
    return _runSaving(
      operation: () => _repository.updatePriceEntry(entry),
      successMessage: 'Price entry updated successfully.',
      failurePrefix: 'Failed to update price entry',
    );
  }

  Future<bool> deletePriceEntry(int id) async {
    return _runSaving(
      operation: () => _repository.deletePriceEntry(id),
      successMessage: 'Price entry deleted successfully.',
      failurePrefix: 'Failed to delete price entry',
    );
  }

  Future<Product> findOrCreateProduct({
    required String name,
    required String brand,
    required int? categoryId,
    String? emoji,
  }) {
    return _repository.findOrCreateProduct(
      name: name,
      brand: brand,
      categoryId: categoryId,
      emoji: emoji,
    );
  }

  Future<bool> _runSaving<T>({
    required Future<T> Function() operation,
    required String successMessage,
    required String failurePrefix,
  }) async {
    isSubmitting = true;
    message = null;
    notifyListeners();
    try {
      await operation();
      message = successMessage;
      return true;
    } catch (error) {
      message = '$failurePrefix: $error';
      return false;
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }
}
