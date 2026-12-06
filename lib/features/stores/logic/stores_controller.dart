import 'package:flutter/foundation.dart';

import '../../../core/utils/unit_converter.dart';
import '../../price_reports/data/models/price_report_model.dart';
import '../data/store_repository.dart';
import '../data/models/store_model.dart';

class StoreSummary {
  final int trackedProductCount;
  final int bestPriceCount;
  final DateTime? latestLoggedAt;

  const StoreSummary({
    required this.trackedProductCount,
    required this.bestPriceCount,
    required this.latestLoggedAt,
  });
}

class StoresController extends ChangeNotifier {
  final StoreRepository _repository;
  bool _disposed = false;

  StoresController({StoreRepository? repository})
    : _repository = repository ?? StoreRepository();

  List<Store> stores = [];
  List<PriceReport> reports = [];
  Map<int, StoreSummary> summaries = {};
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
      reports = await _repository.fetchPriceRecords();
      summaries = _buildSummaries(reports);
    } catch (exception) {
      error = exception.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  StoreSummary summaryForStore(int storeId) =>
      summaries[storeId] ??
      const StoreSummary(
        trackedProductCount: 0,
        bestPriceCount: 0,
        latestLoggedAt: null,
      );

  Map<int, StoreSummary> _buildSummaries(List<PriceReport> records) {
    final latestByStoreProduct = <int, Map<int, PriceReport>>{};
    final latestByProduct = <int, Map<int, PriceReport>>{};
    final latestDates = <int, DateTime>{};

    for (final report in records) {
      final storeLatest = latestByStoreProduct.putIfAbsent(
        report.storeId,
        () => {},
      );
      final storePrevious = storeLatest[report.productId];
      if (storePrevious == null || _isNewer(report, storePrevious)) {
        storeLatest[report.productId] = report;
      }

      final productLatest = latestByProduct.putIfAbsent(
        report.productId,
        () => {},
      );
      final productPrevious = productLatest[report.storeId];
      if (productPrevious == null || _isNewer(report, productPrevious)) {
        productLatest[report.storeId] = report;
      }

      final previousDate = latestDates[report.storeId];
      if (previousDate == null || report.recordedAt.isAfter(previousDate)) {
        latestDates[report.storeId] = report.recordedAt;
      }
    }

    final bestCounts = <int, int>{};
    for (final reportsByStore in latestByProduct.values) {
      final values = reportsByStore.entries
          .map((entry) {
            final report = entry.value;
            final result = const UnitConverter().calculate(
              price: report.price,
              itemCount: report.itemCount,
              sizePerItem: report.sizePerItem,
              unit: report.measurement,
            );
            return (storeId: entry.key, result: result);
          })
          .where(
            (value) =>
                value.result.displayUnitPrice != null &&
                value.result.displayUnitPrice! > 0,
          )
          .toList(growable: false);
      if (values.isEmpty) continue;

      final unitLabel = values.first.result.displayUnitLabel;
      final comparable = values
          .where((value) => value.result.displayUnitLabel == unitLabel)
          .toList(growable: false);
      final lowest = comparable
          .map((value) => value.result.displayUnitPrice!)
          .reduce((first, second) => first < second ? first : second);
      for (final value in comparable) {
        if (value.result.displayUnitPrice == lowest) {
          bestCounts.update(
            value.storeId,
            (count) => count + 1,
            ifAbsent: () => 1,
          );
        }
      }
    }

    return {
      for (final storeId in latestByStoreProduct.keys)
        storeId: StoreSummary(
          trackedProductCount: latestByStoreProduct[storeId]!.length,
          bestPriceCount: bestCounts[storeId] ?? 0,
          latestLoggedAt: latestDates[storeId],
        ),
    };
  }

  bool _isNewer(PriceReport candidate, PriceReport previous) {
    final recorded = candidate.recordedAt.compareTo(previous.recordedAt);
    if (recorded != 0) return recorded > 0;
    final created =
        (candidate.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0))
            .compareTo(
              previous.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0),
            );
    if (created != 0) return created > 0;
    return (candidate.id ?? 0) > (previous.id ?? 0);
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

  Future<bool> addStore(String name, {String? branch, String? location}) async {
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
      final store = await _repository.createStore(
        name.trim(),
        branch: branch,
        location: location,
      );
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

  Future<bool> updateStore(
    int storeId, {
    required String name,
    String? branch,
    String? location,
  }) async {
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
      final updated = await _repository.updateStore(
        storeId,
        name: name,
        branch: branch,
        location: location,
      );
      stores = [
        for (final store in stores)
          if (store.id == storeId) updated else store,
      ];
      return true;
    } catch (exception) {
      error = exception.toString();
      return false;
    } finally {
      isMutating = false;
      notifyListeners();
    }
  }

  Future<int?> priceRecordCount(int storeId) async {
    try {
      return await _repository.countPriceRecords(storeId);
    } catch (exception) {
      error = exception.toString();
      notifyListeners();
      return null;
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
