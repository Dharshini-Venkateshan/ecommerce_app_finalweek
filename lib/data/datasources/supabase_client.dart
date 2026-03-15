import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/constants/env_config.dart';

class SupabaseClientProvider {
  static SupabaseClient? _instance;
  
  static SupabaseClient get instance {
    if (_instance == null) {
      throw Exception('Supabase client not initialized. Call initialize() first.');
    }
    return _instance!;
  }
  
  static Future<void> initialize() async {
    await Supabase.initialize(
      url: EnvConfig.supabaseUrl,
      anonKey: EnvConfig.supabaseAnonKey,
    );
    _instance = Supabase.instance.client;
  }
  
  // Auth helpers
  static User? get currentUser => instance.auth.currentUser;
  static String? get currentUserId => currentUser?.id;
  static bool get isAuthenticated => currentUser != null;
  
  // Database helpers
  static SupabaseQueryBuilder from(String table) => instance.from(table);
  
  // Auth methods
  static GoTrueClient get auth => instance.auth;
  
  // Realtime
  static RealtimeChannel channel(String name) => instance.channel(name);
}