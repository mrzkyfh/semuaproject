import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Cache lokal sederhana untuk membuat konten (kuis, kosakata) tetap tersedia
/// saat offline. Menyimpan list-of-map sebagai JSON di SharedPreferences.
class CacheService {
  CacheService._();

  /// Mengambil data dari [fetch]; bila sukses, di-cache. Bila [fetch] gagal
  /// (mis. offline), mengembalikan data cache terakhir bila ada — kalau tidak,
  /// melempar ulang error aslinya.
  static Future<List<Map<String, dynamic>>> fetchListCached(
    String key,
    Future<List<Map<String, dynamic>>> Function() fetch,
  ) async {
    try {
      final data = await fetch();
      await _save(key, data);
      return data;
    } catch (e) {
      final cached = await _load(key);
      if (cached != null) {
        debugPrint('CacheService: pakai cache "$key" (fetch gagal: $e)');
        return cached;
      }
      rethrow;
    }
  }

  static Future<void> _save(String key, List<Map<String, dynamic>> data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, jsonEncode(data));
    } catch (e) {
      debugPrint('CacheService: gagal menyimpan "$key": $e');
    }
  }

  static Future<List<Map<String, dynamic>>?> _load(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(key);
      if (raw == null) return null;
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }
      return null;
    } catch (e) {
      debugPrint('CacheService: gagal memuat "$key": $e');
      return null;
    }
  }
}
