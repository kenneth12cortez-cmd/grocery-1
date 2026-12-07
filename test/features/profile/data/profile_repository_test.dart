import 'package:flutter_application_1/features/profile/data/profile_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('username uses current and legacy auth metadata keys', () {
    expect(
      SupabaseProfileRepository.usernameFromMetadata({
        'username': 'fresh_user',
        'full_name': 'Legacy User',
      }),
      'fresh_user',
    );
    expect(
      SupabaseProfileRepository.usernameFromMetadata({
        'full_name': 'Legacy User',
      }),
      'Legacy User',
    );
    expect(
      SupabaseProfileRepository.usernameFromMetadata({'username': '  '}),
      'User',
    );
    expect(
      SupabaseProfileRepository.usernameFromProfile({
        'display_name': 'Fresh Shopper',
      }, fallback: 'User'),
      'Fresh Shopper',
    );
    expect(
      SupabaseProfileRepository.usernameFromProfile({
        'display_name': ' ',
      }, fallback: 'Metadata User'),
      'Metadata User',
    );
  });
}
