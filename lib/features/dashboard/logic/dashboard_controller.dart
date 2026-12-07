import 'package:flutter/foundation.dart';

import '../data/dashboard_repository.dart';

class DashboardController extends ChangeNotifier {
  final DashboardRepository _repository;
  bool _disposed = false;

  DashboardController({DashboardRepository? repository})
    : _repository = repository ?? DashboardRepository();

  DashboardData? data;
  bool isLoading = false;
  String? error;

  String get brandName => 'FRESHLY';

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> loadDashboard() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      data = await _repository.fetchDashboardData();
    } catch (exception) {
      error = exception.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
