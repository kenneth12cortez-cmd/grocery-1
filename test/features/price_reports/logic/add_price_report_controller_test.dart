import 'package:flutter_application_1/features/price_reports/data/models/price_report_model.dart';
import 'package:flutter_application_1/features/price_reports/data/price_report_repository.dart';
import 'package:flutter_application_1/features/price_reports/logic/add_price_report_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('defaults legacy measurements to grams for the form', () {
    final legacyEntry = PriceReport(
      productId: 1,
      price: 20,
      measurement: 'pcs',
    );
    final controller = AddPriceReportController(
      existingEntry: legacyEntry,
      repository: PriceReportRepository(
        client: SupabaseClient('http://localhost:54321', 'test-key'),
      ),
    );
    addTearDown(controller.dispose);

    expect(controller.measurement, 'g');
    controller.setMeasurement('pcs');
    expect(controller.measurement, 'g');
  });
}
