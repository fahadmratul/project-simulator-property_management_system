import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static bool _isInitialized = false;
  static bool get isInitialized => _isInitialized;

  static SupabaseClient? get client {
    if (!_isInitialized) return null;
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  static Future<bool> initialize({String? url, String? anonKey}) async {
    // If URL and anonKey are provided, initialize real Supabase
    if (url != null && url.isNotEmpty && anonKey != null && anonKey.isNotEmpty) {
      try {
        await Supabase.initialize(
          url: url,
          anonKey: anonKey,
          authOptions: const FlutterAuthClientOptions(
            authFlowType: AuthFlowType.pkce,
          ),
        );
        _isInitialized = true;
        debugPrint('Supabase initialized successfully.');
        return true;
      } catch (e) {
        debugPrint('Supabase initialization failed: $e');
        _isInitialized = false;
        return false;
      }
    }
    _isInitialized = false;
    return false;
  }
}
