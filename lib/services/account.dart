import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SessionStore extends LocalStorage {
  static const secure = FlutterSecureStorage();
  static const key = 'pcraft.session';
  @override
  Future<void> initialize() async {}
  @override
  Future<bool> hasAccessToken() => secure.containsKey(key: key);
  @override
  Future<String?> accessToken() => secure.read(key: key);
  @override
  Future<void> removePersistedSession() => secure.delete(key: key);
  @override
  Future<void> persistSession(String persistSessionString) =>
      secure.write(key: key, value: persistSessionString);
}

class Account {
  static const url = String.fromEnvironment('SUPABASE_URL');
  static const key = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
  static String get redirect =>
      kIsWeb ? Uri.base.origin : 'kz.pcraft.pcraft://login-callback/';
  static GoTrueClient? auth;
  static Future<void> init() async {
    if (!url.startsWith('https://') || key.isEmpty) return;
    try {
      final instance = await Supabase.initialize(
        url: url,
        publishableKey: key,
        authOptions: FlutterAuthClientOptions(localStorage: SessionStore()),
      );
      auth = instance.client.auth;
    } catch (_) {
      debugPrint('Account service unavailable');
    }
  }
}
