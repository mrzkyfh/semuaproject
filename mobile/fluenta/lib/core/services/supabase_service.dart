import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static SupabaseClient get client => Supabase.instance.client;

  // Auth methods
  static Future<AuthResponse> signUp({
    required String email,
    required String password,
  }) async {
    return await client.auth.signUp(email: email, password: password);
  }

  static Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  static Future<void> signOut() async {
    await client.auth.signOut();
  }

  static User? get currentUser => client.auth.currentUser;

  // Onboarding
  static Future<bool> isOnboardingDone(String userId) async {
    final row = await client
        .from('profiles')
        .select('onboarding_done')
        .eq('id', userId)
        .maybeSingle();
    return (row?['onboarding_done'] as bool?) ?? false;
  }

  static Future<void> setOnboardingDone(String userId) async {
    await client
        .from('profiles')
        .update({'onboarding_done': true})
        .eq('id', userId);
  }

  static Stream<AuthState> get authStateChanges =>
      client.auth.onAuthStateChange;

  // Database methods
  static Future<List<Map<String, dynamic>>> getWords() async {
    final response = await client.from('words').select();
    return List<Map<String, dynamic>>.from(response);
  }

  static Future<void> addWord(Map<String, dynamic> word) async {
    await client.from('words').insert(word);
  }

  static Future<void> updateWord(
    String id,
    Map<String, dynamic> updates,
  ) async {
    await client.from('words').update(updates).eq('id', id);
  }

  static Future<void> deleteWord(String id) async {
    await client.from('words').delete().eq('id', id);
  }

  // User progress methods
  static Future<Map<String, dynamic>?> getUserProgress(String userId) async {
    final response = await client
        .from('user_progress')
        .select()
        .eq('user_id', userId)
        .maybeSingle();
    return response;
  }

  static Future<void> updateUserProgress(
    String userId,
    Map<String, dynamic> progress,
  ) async {
    // onConflict: 'user_id' → perbarui baris yang sudah ada, bukan INSERT baru
    // (mencegah duplicate key pada unique constraint user_progress_user_id_key).
    await client.from('user_progress').upsert(
      {'user_id': userId, ...progress},
      onConflict: 'user_id',
    );
  }

  // Quiz level progress methods
  static Future<List<Map<String, dynamic>>> getQuizLevelProgress(
    String userId,
  ) async {
    final response = await client
        .from('quiz_level_progress')
        .select()
        .eq('user_id', userId);
    return List<Map<String, dynamic>>.from(response);
  }

  static Future<void> saveQuizLevelProgress({
    required String userId,
    required int levelId,
    required int stars,
  }) async {
    await client.from('quiz_level_progress').upsert({
      'user_id': userId,
      'level_id': levelId,
      'stars': stars,
      'completed': stars > 0,
    }, onConflict: 'user_id,level_id');
  }

  // Quiz methods
  static Future<List<Map<String, dynamic>>> getQuizzes() async {
    final response = await client.from('quizzes').select();
    return List<Map<String, dynamic>>.from(response);
  }

  // Quiz content (levels + questions, dikelola lewat panel admin)
  static Future<List<Map<String, dynamic>>> getQuizContentLevels() async {
    final response = await client
        .from('quiz_levels')
        .select()
        .order('order_index', ascending: true);
    return List<Map<String, dynamic>>.from(response);
  }

  static Future<List<Map<String, dynamic>>> getAllQuizQuestions() async {
    final response = await client
        .from('quiz_questions')
        .select()
        .order('order_index', ascending: true);
    return List<Map<String, dynamic>>.from(response);
  }

  static Future<void> saveQuizResult(Map<String, dynamic> result) async {
    await client.from('quiz_results').insert(result);
  }

  // Vocabulary methods
  static Future<List<Map<String, dynamic>>> getUserVocabulary(
    String userId,
  ) async {
    final response = await client
        .from('user_vocabulary')
        .select()
        .eq('user_id', userId);
    return List<Map<String, dynamic>>.from(response);
  }

  static Future<void> addToVocabulary(Map<String, dynamic> vocabulary) async {
    await client.from('user_vocabulary').insert(vocabulary);
  }

  static Future<void> removeFromVocabulary(String userId, String word) async {
    await client
        .from('user_vocabulary')
        .delete()
        .eq('user_id', userId)
        .eq('word', word);
  }

  // ── SRS / review terjadwal ──────────────────────────────────────────────────
  /// Kata yang jatuh tempo direview (next_review_at <= sekarang).
  static Future<List<Map<String, dynamic>>> getDueVocabulary(
    String userId,
  ) async {
    final nowIso = DateTime.now().toUtc().toIso8601String();
    final response = await client
        .from('user_vocabulary')
        .select()
        .eq('user_id', userId)
        .lte('next_review_at', nowIso)
        .order('next_review_at', ascending: true);
    return List<Map<String, dynamic>>.from(response);
  }

  static Future<int> getDueVocabularyCount(String userId) async {
    final nowIso = DateTime.now().toUtc().toIso8601String();
    return await client
        .from('user_vocabulary')
        .count(CountOption.exact)
        .eq('user_id', userId)
        .lte('next_review_at', nowIso);
  }

  static Future<void> updateVocabularyReview(
    dynamic id,
    Map<String, dynamic> srs,
  ) async {
    await client.from('user_vocabulary').update(srs).eq('id', id);
  }

  // Leaderboard (papan peringkat berbasis XP)
  static Future<List<Map<String, dynamic>>> getLeaderboard({
    int limit = 50,
  }) async {
    final response = await client.rpc(
      'get_leaderboard',
      params: {'limit_count': limit},
    );
    return List<Map<String, dynamic>>.from(response as List);
  }

  // Chat history methods
  static Future<List<Map<String, dynamic>>> getChatHistory(
    String userId,
  ) async {
    final response = await client
        .from('chat_history')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(response);
  }

  static Future<void> saveChatMessage(Map<String, dynamic> message) async {
    await client.from('chat_history').insert(message);
  }
}
