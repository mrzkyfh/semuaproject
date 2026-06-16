class ApiConstants {
  // Base URLs
  static const String productionBaseUrl = 'https://omzetai-backend.mrzkyfh.workers.dev';
  static const String developmentBaseUrl = 'http://localhost:8787';
  
  // Use production by default (change to development for local testing)
  static const String baseUrl = productionBaseUrl;
  
  // Supabase
  static const String supabaseUrl = 'https://voopuuoxocqxxysnhxzw.supabase.co';
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InZvb3B1dW94b2NxeHh5c25oeHp3Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzc1NTI2MjAsImV4cCI6MjA5MzEyODYyMH0.iJ-t27vVl9jYX-PM7fSWTvfA-tG5W5zUj1BFOdkhCMA';
  
  // API Endpoints
  static const String productsEndpoint = '/api/products';
  static const String dashboardEndpoint = '/api/dashboard';
  static const String reportsEndpoint = '/api/reports';
  static const String transactionsEndpoint = '/api/transactions';
  static const String checkoutEndpoint = '/api/checkout';
  static const String aiInsightsEndpoint = '/api/ai-insights';
  static const String aiChatEndpoint = '/api/ai-chat';
  static const String expensesEndpoint = '/api/expenses';
  
  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);
  
  // Retry
  static const int maxRetries = 3;
  static const Duration retryDelay = Duration(seconds: 2);
}
