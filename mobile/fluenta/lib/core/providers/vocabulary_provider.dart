import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/cache_service.dart';
import '../services/supabase_service.dart';
import 'user_progress_provider.dart';

// Koleksi "Kata-kataku" milik user (persist di Supabase).
final vocabularyProvider = FutureProvider<List<Map<String, dynamic>>>((
  ref,
) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return [];

  return await SupabaseService.getUserVocabulary(user.id);
});

// Katalog kata yang dikelola admin (tabel `words`). Bila tabel masih kosong,
// pakai data bawaan agar layar tetap berisi.
final vocabularyCatalogProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  try {
    final rows = await CacheService.fetchListCached(
      'cache_words_catalog',
      SupabaseService.getWords,
    );
    return rows.isEmpty ? defaultVocabulary : rows;
  } catch (_) {
    // Offline & belum ada cache → pakai data bawaan.
    return defaultVocabulary;
  }
});

// Kata yang jatuh tempo direview (SRS).
final dueVocabularyProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return [];
  return SupabaseService.getDueVocabulary(user.id);
});

// Jumlah kata yang jatuh tempo (untuk badge/banner).
final dueVocabularyCountProvider =
    FutureProvider.autoDispose<int>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return 0;
  return SupabaseService.getDueVocabularyCount(user.id);
});

/// Data kosakata bawaan (fallback saat tabel `words` kosong).
const defaultVocabulary = <Map<String, dynamic>>[
  {
    'word': 'Eloquent',
    'pronunciation': '/ˈɛləkwənt/',
    'definition': 'Fasih atau persuasif dalam berbicara maupun menulis.',
    'level': 'Frasa Fasih',
    'category': 'Bisnis',
  },
  {
    'word': 'Serendipity',
    'pronunciation': '/ˌsɛrənˈdɪpɪti/',
    'definition':
        'Kejadian dan perkembangan peristiwa secara kebetulan dengan cara yang menyenangkan atau menguntungkan.',
    'level': 'Kata Hari Ini',
    'category': 'Semua',
    'isWordOfDay': true,
  },
  {
    'word': 'Resilience',
    'pronunciation': '/rɪˈzɪliəns/',
    'definition': 'Kemampuan untuk pulih dengan cepat dari kesulitan.',
    'level': 'Menengah',
    'category': 'Perjalanan',
  },
  {
    'word': 'Ubiquitous',
    'pronunciation': '/juːˈbɪkwɪtəs/',
    'definition': 'Hadir, muncul, atau ditemukan di mana-mana.',
    'level': 'Mahir',
    'category': 'Semua',
  },
  {
    'word': 'Melancholy',
    'pronunciation': '/ˈmɛlənkɒli/',
    'definition':
        'Perasaan sedih yang mendalam, biasanya tanpa sebab yang jelas.',
    'level': 'Menengah',
    'category': 'Semua',
  },
];

// Vocabulary controller using Notifier
class VocabularyController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() {
    return const AsyncValue.data(null);
  }

  Future<void> addWord({
    required String userId,
    required String word,
    required String translation,
    required String pronunciation,
    required String definition,
    String? level,
  }) async {
    state = const AsyncValue.loading();
    try {
      await SupabaseService.addToVocabulary({
        'user_id': userId,
        'word': word,
        'translation': translation,
        'pronunciation': pronunciation,
        'definition': definition,
        'level': level ?? 'beginner',
        'mastery': 0.0,
        'created_at': DateTime.now().toIso8601String(),
      });
      state = const AsyncValue.data(null);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> updateMastery({
    required String wordId,
    required double mastery,
  }) async {
    state = const AsyncValue.loading();
    try {
      await SupabaseService.updateWord(wordId, {'mastery': mastery});
      state = const AsyncValue.data(null);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}

final vocabularyControllerProvider =
    NotifierProvider<VocabularyController, AsyncValue<void>>(() {
      return VocabularyController();
    });
