import 'package:flutter/foundation.dart';

class DashboardController extends ChangeNotifier {
  String get brandName => 'FRESHLY';
  String get welcomeMessage => 'Welcome to Freshly!';
  String get description =>
      'Find stores and compare prices reported by other users.';
  String get exploreTitle => 'Explore';
  String get storesTitle => 'Browse Stores';
  String get storesDescription => 'View available supermarkets';
}
