import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Pelafalan (text-to-speech) kata/kalimat bahasa Inggris.
class TtsService {
  TtsService._();
  static final TtsService instance = TtsService._();

  final FlutterTts _tts = FlutterTts();
  bool _configured = false;

  Future<void> _ensureConfigured() async {
    if (_configured) return;
    try {
      await _tts.setLanguage('en-US');
      await _tts.setSpeechRate(0.45); // sedikit lebih pelan untuk pembelajar
      await _tts.setPitch(1.0);
      _configured = true;
    } catch (e) {
      debugPrint('TtsService: gagal konfigurasi: $e');
    }
  }

  /// Mengucapkan [text] dalam bahasa Inggris. Aman dipanggil berulang.
  Future<void> speak(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    await _ensureConfigured();
    try {
      await _tts.stop();
      await _tts.speak(trimmed);
    } catch (e) {
      debugPrint('TtsService: gagal speak: $e');
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }
}
