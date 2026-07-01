import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Pelafalan (text-to-speech) kata/kalimat bahasa Inggris.
///
/// iOS 17+ → pakai voice neural "enhanced" bawaan Apple (Nicky/Zoe/Evan).
/// Android  → pilih voice en-US terbaik yang tersedia.
/// Semua gratis, tidak butuh API key.
class TtsService {
  TtsService._();
  static final TtsService instance = TtsService._();

  final FlutterTts _tts = FlutterTts();
  bool _configured = false;

  // Urutan preferensi voice iOS — dicoba dari atas ke bawah.
  // "Enhanced" = neural voice Apple berkualitas tinggi.
  static const _iosVoicePreferences = [
    'com.apple.voice.enhanced.en-US.Nicky',   // natural, netral
    'com.apple.voice.enhanced.en-US.Evan',    // male, jelas
    'com.apple.voice.enhanced.en-US.Zoe',     // female, natural
    'com.apple.voice.premium.en-US.Zoe',      // premium (iOS 17+)
    'com.apple.voice.enhanced.en-GB.Daniel',  // British fallback
  ];

  Future<void> _ensureConfigured() async {
    if (_configured) return;
    try {
      await _tts.setLanguage('en-US');
      await _tts.setSpeechRate(0.42);   // sedikit lambat, cocok untuk belajar
      await _tts.setPitch(1.0);
      await _tts.setVolume(1.0);

      if (Platform.isIOS) {
        await _applyBestIosVoice();
        // Shared audio session agar tidak matikan musik background.
        await _tts.setSharedInstance(true);
        await _tts.setIosAudioCategory(
          IosTextToSpeechAudioCategory.ambient,
          [
            IosTextToSpeechAudioCategoryOptions.allowBluetooth,
            IosTextToSpeechAudioCategoryOptions.allowBluetoothA2DP,
            IosTextToSpeechAudioCategoryOptions.mixWithOthers,
          ],
          IosTextToSpeechAudioMode.voicePrompt,
        );
      } else if (Platform.isAndroid) {
        await _applyBestAndroidVoice();
      }

      _configured = true;
    } catch (e) {
      debugPrint('TtsService: gagal konfigurasi: $e');
      _configured = true; // jangan retry terus kalau gagal
    }
  }

  Future<void> _applyBestIosVoice() async {
    try {
      final voices = await _tts.getVoices as List?;
      if (voices == null) return;

      final available = voices
          .whereType<Map>()
          .map((v) => v['identifier']?.toString() ?? '')
          .toSet();

      for (final preferred in _iosVoicePreferences) {
        if (available.contains(preferred)) {
          await _tts.setVoice({'name': preferred, 'locale': 'en-US'});
          debugPrint('TtsService: voice → $preferred');
          return;
        }
      }
      debugPrint('TtsService: pakai voice default en-US');
    } catch (e) {
      debugPrint('TtsService: gagal pilih voice iOS: $e');
    }
  }

  Future<void> _applyBestAndroidVoice() async {
    try {
      final voices = await _tts.getVoices as List?;
      if (voices == null) return;

      // Cari voice en-US dengan network=false (offline neural) atau terbaik.
      final enUs = voices
          .whereType<Map>()
          .where((v) =>
              (v['locale']?.toString() ?? '').startsWith('en-US') ||
              (v['locale']?.toString() ?? '').startsWith('en_US'))
          .toList();

      if (enUs.isNotEmpty) {
        final v = enUs.first;
        await _tts.setVoice({
          'name': v['name']?.toString() ?? '',
          'locale': 'en-US',
        });
        debugPrint('TtsService: Android voice → ${v['name']}');
      }
    } catch (e) {
      debugPrint('TtsService: gagal pilih voice Android: $e');
    }
  }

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
