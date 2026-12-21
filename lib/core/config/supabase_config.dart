import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  // TODO: Replace with actual Supabase credentials from your Dashboard
  static const String supabaseUrl = 'https://migrtsrgfyuyziinawqm.supabase.co';
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im1pZ3J0c3JnZnl1eXppaW5hd3FtIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzUyNDAyNDMsImV4cCI6MjA5MDgxNjI0M30.0U8Tj-GWa0xc9yarWyUdV8D_KY-XHvV9tdBjuo4uQfg';
  
  static Future<void> initialize() async {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
    );
  }
  
  static SupabaseClient get client => Supabase.instance.client;
}
