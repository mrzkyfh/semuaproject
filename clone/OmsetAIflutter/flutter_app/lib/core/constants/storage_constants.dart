class StorageConstants {
  // Hive Box Names
  static const String authBox = 'auth_box';
  static const String settingsBox = 'settings_box';
  static const String cartBox = 'cart_box';
  
  // Hive Keys
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userIdKey = 'user_id';
  static const String userEmailKey = 'user_email';
  static const String expiresAtKey = 'expires_at';
  
  // Settings Keys
  static const String themeKey = 'theme';
  static const String languageKey = 'language';
  static const String offlineModeKey = 'offline_mode';
  static const String lastSyncKey = 'last_sync';
  static const String autoSyncKey = 'auto_sync';
  static const String syncFrequencyKey = 'sync_frequency';
  
  // SQLite Database
  static const String databaseName = 'omzetai.db';
  static const int databaseVersion = 1;
  
  // SQLite Tables
  static const String pendingTransactionsTable = 'pending_transactions';
  static const String productsCacheTable = 'products_cache';
  static const String dashboardCacheTable = 'dashboard_cache';
  
  // Cache Duration
  static const Duration productsCacheDuration = Duration(minutes: 5);
  static const Duration dashboardCacheDuration = Duration(minutes: 1);
}
