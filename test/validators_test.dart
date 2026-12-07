import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/core/utils/validators.dart';

void main() {
  group('Validators', () {
    test('validates email and password rules', () {
      expect(Validators.email('shopper@example.com'), isNull);
      expect(Validators.email('invalid-email'), isNotNull);
      expect(Validators.username('FreshShopper'), isNull);
      expect(Validators.username('   '), isNotNull);
      expect(Validators.password('secret1'), isNull);
      expect(Validators.password('short'), isNotNull);
      expect(Validators.confirmPassword('secret1', 'secret1'), isNull);
      expect(Validators.confirmPassword('different', 'secret1'), isNotNull);
    });

    test('accepts only positive finite prices and quantities', () {
      expect(Validators.price('85.50'), isNull);
      expect(Validators.price('0'), isNotNull);
      expect(Validators.price('NaN'), isNotNull);
      expect(Validators.quantity('2'), isNull);
      expect(Validators.quantity('0'), isNotNull);
    });
  });
}
