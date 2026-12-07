import 'package:flutter/foundation.dart';

import '../../profile/data/profile_repository.dart';
import '../data/dashboard_repository.dart';

class DashboardController extends ChangeNotifier {
  final DashboardRepository _repository;
  final ProfileRepository _profileRepository;
  bool _disposed = false;

  DashboardController({
    DashboardRepository? repository,
    ProfileRepository? profileRepository,
  }) : _repository = repository ?? DashboardRepository(),
       _profileRepository = profileRepository ?? SupabaseProfileRepository();

  DashboardData? data;
  bool isLoading = false;
  String? error;

  String get brandName => 'FRESHLY';
  String get username => _profileRepository.username;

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
