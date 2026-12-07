import 'package:supabase_flutter/supabase_flutter.dart';

abstract class ProfileRepository {
  String get username;
  String get bio;
  String get email;

  Future<void> ensureProfile({
    required String userId,
    required String username,
  });

  Future<String> fetchUsername();

  Future<void> updateProfile({required String username, required String bio});

  Future<void> signOut();
}

class SupabaseProfileRepository implements ProfileRepository {
  final SupabaseClient _client;

  SupabaseProfileRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  @override
  String get username =>
      usernameFromMetadata(_client.auth.currentUser?.userMetadata);

  @override
  String get bio =>
      _client.auth.currentUser?.userMetadata?['bio']?.toString() ?? '';

  @override
  String get email => _client.auth.currentUser?.email ?? '';

  static String usernameFromMetadata(Map<String, dynamic>? metadata) {
    for (final key in ['username', 'full_name', 'display_name']) {
      final value = metadata?[key]?.toString().trim();
      if (value != null && value.isNotEmpty) return value;
    }
    return 'User';
  }

  static String usernameFromProfile(
    Map<String, dynamic>? profile, {
    required String fallback,
  }) {
    final value = profile?['display_name']?.toString().trim();
    return value == null || value.isEmpty ? fallback : value;
  }

  @override
  Future<void> ensureProfile({
    required String userId,
    required String username,
  }) async {
    await _client.from('profiles').upsert({
      'id': userId,
      'display_name': username,
    }, onConflict: 'id');
  }

  @override
  Future<String> fetchUsername() async {
    final user = _client.auth.currentUser;
    if (user == null) return username;

    final profile = await _client
        .from('profiles')
        .select('display_name')
        .eq('id', user.id)
        .maybeSingle();
    return usernameFromProfile(profile, fallback: username);
  }

  @override
  Future<void> updateProfile({
    required String username,
    required String bio,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) throw StateError('No authenticated user is available.');

    await _client.auth.updateUser(
      UserAttributes(data: {'username': username, 'bio': bio}),
    );
    await ensureProfile(userId: user.id, username: username);
  }

  @override
  Future<void> signOut() => _client.auth.signOut();
}
