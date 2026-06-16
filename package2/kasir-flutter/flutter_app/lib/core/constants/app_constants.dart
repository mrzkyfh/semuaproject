class AppConstants {
  // App Info
  static const String appName = 'OmzetAi';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'Smart POS System with AI Assistant';
  
  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;
  
  // Sync
  static const int maxPendingTransactions = 100;
  static const int maxRetryAttempts = 5;
  static const Duration syncInterval = Duration(minutes: 5);
  
  // UI
  static const double defaultPadding = 16.0;
  static const double defaultRadius = 12.0;
  static const double defaultElevation = 2.0;
  
  // Animation
  static const Duration defaultAnimationDuration = Duration(milliseconds: 300);
  static const Duration shortAnimationDuration = Duration(milliseconds: 150);
  static const Duration longAnimationDuration = Duration(milliseconds: 500);
  
  // Debounce
  static const Duration searchDebounce = Duration(milliseconds: 500);
  
  // Payment Methods
  static const List<String> paymentMethods = ['tunai', 'qris', 'transfer'];
  
  // Transaction Status
  static const String statusPending = 'pending';
  static const String statusSyncing = 'syncing';
  static const String statusSynced = 'synced';
  static const String statusFailed = 'failed';
  static const String statusPaid = 'paid';
  
  // Date Formats
  static const String dateFormat = 'dd MMM yyyy';
  static const String timeFormat = 'HH:mm';
  static const String dateTimeFormat = 'dd MMM yyyy HH:mm';
  
  // Currency
  static const String currencySymbol = 'Rp';
  static const String currencyLocale = 'id_ID';
}
