import 'package:supabase_flutter/supabase_flutter.dart';

abstract final class AppConfig {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const authRedirectUrl = 'com.umkmgo.app://login-callback/';

  static bool get hasSupabaseConfig {
    final uri = Uri.tryParse(supabaseUrl);
    return uri != null &&
        uri.scheme == 'https' &&
        uri.host.isNotEmpty &&
        supabaseAnonKey.isNotEmpty;
  }

  static Future<void> initializeSupabase() async {
    if (!hasSupabaseConfig) return;
    await Supabase.initialize(
      url: supabaseUrl,
      publishableKey: supabaseAnonKey,
    );
  }
}
