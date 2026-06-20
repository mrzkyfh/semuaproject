import 'dart:developer' as developer;

import 'package:supabase_flutter/supabase_flutter.dart';

/// Klien chat AI. Memanggil Edge Function `cerebras-chat` (proxy) sehingga
/// API key Cerebras TIDAK PERNAH disimpan di aplikasi. Bila proxy gagal/belum
/// di-deploy, otomatis memakai terjemahan offline sederhana.
class CerebrasService {
  static const String _functionName = 'cerebras-chat';

  /// Mode terjemah: Indonesia → Inggris + tips.
  Future<String> sendMessage(String text) async {
    return _invoke(
      body: {'text': text, 'mode': 'translate'},
      onFailure: (reason) => _fallbackTranslation(text, reason: reason),
    );
  }

  /// Mode percakapan: balasan natural + koreksi tata bahasa. [history] berisi
  /// pasangan {'role': 'user'|'assistant', 'content': ...} untuk konteks.
  Future<String> sendConversation(
    String text,
    List<Map<String, String>> history,
  ) async {
    return _invoke(
      body: {'text': text, 'mode': 'conversation', 'history': history},
      onFailure: (_) =>
          "Sorry, I can't reach the server right now. Let's try again in a bit! 🔌",
    );
  }

  Future<String> _invoke({
    required Map<String, dynamic> body,
    required String Function(String reason) onFailure,
  }) async {
    try {
      final response = await Supabase.instance.client.functions.invoke(
        _functionName,
        body: body,
      );

      if (response.status != 200) {
        return onFailure('Server AI mengembalikan status ${response.status}.');
      }

      final content = _readContent(response.data);
      return content.isNotEmpty
          ? content
          : onFailure('Server AI mengembalikan respons kosong.');
    } catch (e) {
      developer.log(
        'Cerebras proxy request failed',
        name: 'CerebrasService',
        error: e,
      );
      return onFailure('Tidak dapat menghubungi server AI.');
    }
  }

  String _readContent(dynamic data) {
    if (data is Map && data['content'] is String) {
      return (data['content'] as String).trim();
    }
    return '';
  }

  String _fallbackTranslation(String text, {String? reason}) {
    final normalized = text.trim().toLowerCase().replaceAll(
      RegExp(r'[^\w\s]'),
      '',
    );
    final phraseTranslation = _phraseTranslations[normalized];

    if (phraseTranslation != null) {
      return phraseTranslation;
    }

    final translatedWords = normalized
        .split(RegExp(r'\s+'))
        .map(_translateWord)
        .join(' ');

    final status = reason == null ? '' : '\nStatus: $reason';
    return 'Terjemahan: $translatedWords$status\nTips: Ini terjemahan offline ya — koneksi ke AI lagi putus. Coba lagi sebentar! 🔌';
  }

  String _translateWord(String word) {
    if (_wordTranslations.containsKey(word)) {
      return _wordTranslations[word]!;
    }

    if (word.endsWith('nya')) {
      final baseWord = word.substring(0, word.length - 3);
      final baseTranslation = _wordTranslations[baseWord];
      if (baseTranslation != null) {
        return 'the $baseTranslation';
      }
    }

    return word;
  }

  static const Map<String, String> _phraseTranslations = {
    'apakah kamu sudah makan':
        'Terjemahan: Have you eaten yet?\nTips: "Sudah" itu bisa jadi "already" atau "yet" — tergantung kalimatnya positif atau negatif. Keren kan? 😄',
    'kamu apa kabar':
        'Terjemahan: How are you?\nTips: Versi yang lebih natural di Indonesia adalah "Apa kabar?" — lebih singkat dan enak diucapkan! 😊',
    'apa kabar':
        'Terjemahan: How are you?\nTips: Meski artinya harfiah "what news", orang pakai ini buat nyapa — sama kayak "How are you?" di Inggris! 👋',
    'kok campuran bahasanya':
        'Terjemahan: Why is the language mixed?\nTips: "Kok" itu kata ajaib buat nanya dengan nada heran — kayak "how come" atau "why" tapi lebih santai! 😄',
    'ko campuran bahasanya':
        'Terjemahan: Why is the language mixed?\nTips: "Ko" itu versi singkat dari "kok" — sering dipakai di chat biar lebih cepat nulisnya! ⚡',
    'kok campuran':
        'Terjemahan: Why is it mixed?\nTips: "Campuran" = "mixed" — gampang banget diinget karena bunyinya mirip! 🎯',
    'ko campuran':
        'Terjemahan: Why is it mixed?\nTips: "Campuran" = "mixed" — kata yang sering muncul di percakapan sehari-hari! 💬',
    'saya mau belajar bahasa inggris':
        'Terjemahan: I want to learn English.\nTips: "Mau" itu serba guna banget — bisa jadi "want to" atau "going to". Dua-duanya bener! 🙌',
    'selamat pagi':
        'Terjemahan: Good morning.\nTips: Pakai ini sebelum jam 12 siang ya — kalau siang bilang "Good afternoon", kalau malam "Good evening"! ☀️',
    'terima kasih':
        'Terjemahan: Thank you.\nTips: Balasannya "You\'re welcome" atau "sama-sama" kalau lagi ngobrol sama orang Indonesia! 😊',
  };

  static const Map<String, String> _wordTranslations = {
    'aku': 'i',
    'saya': 'i',
    'kamu': 'you',
    'anda': 'you',
    'dia': 'he/she',
    'mereka': 'they',
    'kami': 'we',
    'kita': 'we',
    'apakah': 'do/does',
    'apa': 'what',
    'kabar': 'news',
    'kok': 'why',
    'ko': 'why',
    'kenapa': 'why',
    'sudah': 'already',
    'belum': 'not yet',
    'makan': 'eat',
    'minum': 'drink',
    'belajar': 'learn',
    'bahasa': 'language',
    'inggris': 'english',
    'indonesia': 'indonesian',
    'mau': 'want',
    'ingin': 'want',
    'campuran': 'mixed',
    'bahasanya': 'the language',
    'pergi': 'go',
    'ke': 'to',
    'rumah': 'home',
    'sekolah': 'school',
    'pagi': 'morning',
    'siang': 'afternoon',
    'malam': 'night',
    'terima': 'accept',
    'kasih': 'love',
  };
}
