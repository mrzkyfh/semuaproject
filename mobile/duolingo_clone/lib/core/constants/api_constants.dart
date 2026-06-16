class ApiConstants {
  static const String cerebrasApiKey = String.fromEnvironment(
    'CEREBRAS_API_KEY',
    defaultValue: 'csk-m66dfwpwv6xknm548hjhy4tn5ttrh6n584fwd94cyyy823kx',
  );

  static const String cerebrasBaseUrl = 'https://api.cerebras.ai/v1';
  static const String cerebrasModel = 'gpt-oss-120b';

  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://mqyfxhurtobnbktawfcq.supabase.co',
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im1xeWZ4aHVydG9ibmJrdGF3ZmNxIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODExNzMwMDcsImV4cCI6MjA5Njc0OTAwN30.JB7bhi13pfJoAZoRFKY9Y7iu4e0xBJa7wy5Gf_J-Dr0',
  );

  static bool get hasCerebrasApiKey => cerebrasApiKey.trim().isNotEmpty;
}
