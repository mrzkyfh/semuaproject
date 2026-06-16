import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/product.dart';
import '../models/cart_item.dart';
import '../models/transaction.dart';

class HiveService {
  static const String authBoxName = 'auth_box';
  static const String settingsBoxName = 'settings_box';
  static const String cartBoxName = 'cart_box';
  static const String cacheBoxName = 'cache_box';

  // Initialize Hive
  static Future<void> init() async {
    if (kIsWeb) {
      // Web doesn't need initFlutter
      await Hive.initFlutter();
    } else {
      await Hive.initFlutter();
    }

    // Register adapters
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(ProductAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(CartItemAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(TransactionAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(TransactionItemAdapter());
    }

    // Open boxes
    await Hive.openBox(authBoxName);
    await Hive.openBox(settingsBoxName);
    await Hive.openBox<CartItem>(cartBoxName);
    await Hive.openBox(cacheBoxName);
  }

  // Auth Box
  static Box getAuthBox() => Hive.box(authBoxName);

  static Future<void> saveToken(String token) async {
    final box = getAuthBox();
    await box.put('access_token', token);
  }

  static String? getToken() {
    final box = getAuthBox();
    return box.get('access_token');
  }

  static Future<void> saveRefreshToken(String token) async {
    final box = getAuthBox();
    await box.put('refresh_token', token);
  }

  static String? getRefreshToken() {
    final box = getAuthBox();
    return box.get('refresh_token');
  }

  static Future<void> saveUserId(String userId) async {
    final box = getAuthBox();
    await box.put('user_id', userId);
  }

  static String? getUserId() {
    final box = getAuthBox();
    return box.get('user_id');
  }

  static Future<void> saveUserEmail(String email) async {
    final box = getAuthBox();
    await box.put('user_email', email);
  }

  static String? getUserEmail() {
    final box = getAuthBox();
    return box.get('user_email');
  }

  static Future<void> clearAuth() async {
    final box = getAuthBox();
    await box.clear();
  }

  // Settings Box
  static Box getSettingsBox() => Hive.box(settingsBoxName);

  static Future<void> saveAutoSync(bool enabled) async {
    final box = getSettingsBox();
    await box.put('auto_sync', enabled);
  }

  static bool getAutoSync() {
    final box = getSettingsBox();
    return box.get('auto_sync', defaultValue: true);
  }

  static Future<void> saveSyncFrequency(int minutes) async {
    final box = getSettingsBox();
    await box.put('sync_frequency', minutes);
  }

  static int getSyncFrequency() {
    final box = getSettingsBox();
    return box.get('sync_frequency', defaultValue: 15);
  }

  static Future<void> saveLastSyncTime(DateTime time) async {
    final box = getSettingsBox();
    await box.put('last_sync_time', time.toIso8601String());
  }

  static DateTime? getLastSyncTime() {
    final box = getSettingsBox();
    final timeStr = box.get('last_sync_time');
    return timeStr != null ? DateTime.parse(timeStr) : null;
  }

  static Future<void> saveThemeMode(String mode) async {
    final box = getSettingsBox();
    await box.put('theme_mode', mode);
  }

  static String getThemeMode() {
    final box = getSettingsBox();
    return box.get('theme_mode', defaultValue: 'light');
  }

  static Future<void> saveLanguage(String language) async {
    final box = getSettingsBox();
    await box.put('language', language);
  }

  static String getLanguage() {
    final box = getSettingsBox();
    return box.get('language', defaultValue: 'id');
  }

  // Cart Box
  static Box<CartItem> getCartBox() => Hive.box<CartItem>(cartBoxName);

  static Future<void> addToCart(CartItem item) async {
    final box = getCartBox();
    await box.put(item.product.id, item);
  }

  static Future<void> removeFromCart(String productId) async {
    final box = getCartBox();
    await box.delete(productId);
  }

  static Future<void> clearCart() async {
    final box = getCartBox();
    await box.clear();
  }

  static List<CartItem> getCartItems() {
    final box = getCartBox();
    return box.values.toList();
  }

  static CartItem? getCartItem(String productId) {
    final box = getCartBox();
    return box.get(productId);
  }

  static int getCartItemCount() {
    final box = getCartBox();
    return box.length;
  }

  static double getCartTotal() {
    final box = getCartBox();
    return box.values.fold(0.0, (sum, item) => sum + item.subtotal);
  }

  // Cache Box
  static Box getCacheBox() => Hive.box(cacheBoxName);

  static Future<void> saveDashboardCache(Map<String, dynamic> data) async {
    final box = getCacheBox();
    await box.put('dashboard_cache', data);
    await box.put('dashboard_cache_time', DateTime.now().toIso8601String());
  }

  static Map<String, dynamic>? getDashboardCache() {
    final box = getCacheBox();
    return box.get('dashboard_cache');
  }

  static DateTime? getDashboardCacheTime() {
    final box = getCacheBox();
    final timeStr = box.get('dashboard_cache_time');
    return timeStr != null ? DateTime.parse(timeStr) : null;
  }

  static Future<void> saveProductsCache(List<Map<String, dynamic>> products) async {
    final box = getCacheBox();
    await box.put('products_cache', products);
    await box.put('products_cache_time', DateTime.now().toIso8601String());
  }

  static List<Map<String, dynamic>>? getProductsCache() {
    final box = getCacheBox();
    final data = box.get('products_cache');
    return data != null ? List<Map<String, dynamic>>.from(data) : null;
  }

  static DateTime? getProductsCacheTime() {
    final box = getCacheBox();
    final timeStr = box.get('products_cache_time');
    return timeStr != null ? DateTime.parse(timeStr) : null;
  }

  static Future<void> clearCache() async {
    final box = getCacheBox();
    await box.clear();
  }

  // Chat History
  static Future<void> saveChatHistory(List<Map<String, dynamic>> messages) async {
    final box = getCacheBox();
    await box.put('chat_history', messages);
  }

  static List<Map<String, dynamic>> getChatHistory() {
    final box = getCacheBox();
    final data = box.get('chat_history');
    return data != null ? List<Map<String, dynamic>>.from(data) : [];
  }

  static Future<void> clearChatHistory() async {
    final box = getCacheBox();
    await box.delete('chat_history');
  }

  // Close all boxes
  static Future<void> closeAll() async {
    await Hive.close();
  }
}

// Hive Service Provider
final hiveServiceProvider = Provider<HiveService>((ref) {
  return HiveService();
});
