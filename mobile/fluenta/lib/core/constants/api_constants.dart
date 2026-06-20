class ApiConstants {
  // ── Supabase ────────────────────────────────────────────────────────────────
  // URL & anon key aman berada di klien (anon key memang dirancang publik dan
  // dilindungi RLS). Bisa dioverride saat build via --dart-define.
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://xdlrobokiaecthbspjcw.supabase.co',
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InhkbHJvYm9raWFlY3RoYnNwamN3Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzc4OTIxOTIsImV4cCI6MjA5MzQ2ODE5Mn0.qx-vS7Jefyq4OnR1eccK7cIJBfPFz_voiBqudahhMbc',
  );

  // Catatan: API key Cerebras TIDAK lagi disimpan di klien. Panggilan AI
  // melewati Edge Function `cerebras-chat` yang menyimpan key sebagai secret
  // di server (lihat supabase/functions/cerebras-chat).
}
