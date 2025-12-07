import 'package:supabase_flutter/supabase_flutter.dart';
import '../utils/config.dart';

/// Base Supabase service
class SupabaseService {
  static bool _initialized = false;
  
  static Future<void> initialize() async {
    // Skip initialization if credentials are not configured
    if (SupabaseConfig.supabaseUrl == 'YOUR_SUPABASE_URL' ||
        SupabaseConfig.supabaseAnonKey == 'YOUR_SUPABASE_ANON_KEY') {
      // Don't initialize Supabase if credentials aren't configured
      // The app UI will still load, but auth/data features won't work
      _initialized = false;
      return;
    }
    
    if (_initialized) return;
    
    try {
      await Supabase.initialize(
        url: SupabaseConfig.supabaseUrl,
        anonKey: SupabaseConfig.supabaseAnonKey,
      );
      _initialized = true;
    } catch (e) {
      // Silently fail if Supabase can't be initialized
      _initialized = false;
    }
  }

  static SupabaseClient? get client {
    if (!_initialized) {
      return null;
    }
    try {
      return Supabase.instance.client;
    } catch (e) {
      return null;
    }
  }
}

