import 'package:supabase_flutter/supabase_flutter.dart';

import '../../quiz/data/quiz_data.dart';
import 'admin_models.dart';

/// Semua query khusus admin. Akses ke data ini dijaga oleh RLS di Supabase
/// (lihat ADMIN_SQL.sql) — non-admin akan menerima hasil kosong / error.
class AdminService {
  static SupabaseClient get _db => Supabase.instance.client;

  // ── Role ──────────────────────────────────────────────────────────────────
  /// Mengembalikan role profil user yang sedang login ('user' / 'admin').
  static Future<String> currentRole() async {
    final user = _db.auth.currentUser;
    if (user == null) return 'user';
    final row = await _db
        .from('profiles')
        .select('role')
        .eq('id', user.id)
        .maybeSingle();
    return (row?['role'] as String?) ?? 'user';
  }

  // ── Dashboard ───────────────────────────────────────────────────────────────
  static Future<AdminStats> getStats() async {
    final users = await _db.from('profiles').count(CountOption.exact);
    final admins = await _db
        .from('profiles')
        .count(CountOption.exact)
        .eq('role', 'admin');
    final words = await _db.from('words').count(CountOption.exact);
    final levels = await _db.from('quiz_levels').count(CountOption.exact);
    final questions = await _db.from('quiz_questions').count(CountOption.exact);
    final completed = await _db
        .from('quiz_level_progress')
        .count(CountOption.exact)
        .eq('completed', true);

    return AdminStats(
      userCount: users,
      adminCount: admins,
      wordCount: words,
      levelCount: levels,
      questionCount: questions,
      completedLevels: completed,
    );
  }

  // ── Users ─────────────────────────────────────────────────────────────────
  static Future<List<AdminUserRow>> getUsers() async {
    final rows = await _db
        .from('profiles')
        .select()
        .order('created_at', ascending: false);
    return rows.map((r) => AdminUserRow.fromMap(r)).toList();
  }

  static Future<void> setUserRole(String userId, String role) async {
    await _db.from('profiles').update({'role': role}).eq('id', userId);
  }

  /// Menghapus data user (profil + progress). Catatan: akun auth itu sendiri
  /// hanya bisa dihapus dengan service_role key, jadi tidak dilakukan di sini.
  static Future<void> deleteUserData(String userId) async {
    await _db.from('quiz_level_progress').delete().eq('user_id', userId);
    await _db.from('user_progress').delete().eq('user_id', userId);
    await _db.from('profiles').delete().eq('id', userId);
  }

  // ── Words (skema dinamis — form mengikuti kolom yang ada) ───────────────────
  static Future<List<Map<String, dynamic>>> getWords() async {
    final rows = await _db.from('words').select();
    return List<Map<String, dynamic>>.from(rows);
  }

  static Future<void> addWord(Map<String, dynamic> word) async {
    await _db.from('words').insert(word);
  }

  static Future<void> updateWord(
    dynamic id,
    Map<String, dynamic> updates,
  ) async {
    await _db.from('words').update(updates).eq('id', id);
  }

  static Future<void> deleteWord(dynamic id) async {
    await _db.from('words').delete().eq('id', id);
  }

  // ── Quiz levels ─────────────────────────────────────────────────────────────
  static Future<List<QuizLevelRow>> getLevels() async {
    final rows = await _db
        .from('quiz_levels')
        .select()
        .order('order_index', ascending: true);
    return rows.map((r) => QuizLevelRow.fromMap(r)).toList();
  }

  static Future<void> addLevel(QuizLevelRow level) async {
    await _db.from('quiz_levels').insert(level.toMap());
  }

  static Future<void> updateLevel(int id, QuizLevelRow level) async {
    await _db
        .from('quiz_levels')
        .update({...level.toMap(), 'updated_at': DateTime.now().toIso8601String()})
        .eq('id', id);
  }

  static Future<void> deleteLevel(int id) async {
    await _db.from('quiz_levels').delete().eq('id', id);
  }

  /// Mengisi tabel quiz_levels & quiz_questions dengan data bawaan
  /// ([QuizData.getLevels]). Dipakai untuk seed awal saat tabel masih kosong.
  static Future<void> seedDefaultQuiz() async {
    final levels = QuizData.getLevels();
    for (final level in levels) {
      final inserted = await _db
          .from('quiz_levels')
          .insert({
            'title': level.title,
            'description': level.description,
            'category': level.category,
            'order_index': level.id,
            'is_locked': level.isLocked,
          })
          .select('id')
          .single();
      final levelId = (inserted['id'] as num).toInt();

      var order = 1;
      final questions = level.questions
          .map((q) => {
                'level_id': levelId,
                'question': q.question,
                'options': q.options,
                'correct_answer_index': q.correctAnswerIndex,
                'explanation': q.explanation,
                'difficulty': q.difficulty,
                'order_index': order++,
              })
          .toList();
      if (questions.isNotEmpty) {
        await _db.from('quiz_questions').insert(questions);
      }
    }
  }

  // ── Quiz questions ──────────────────────────────────────────────────────────
  static Future<List<QuizQuestionRow>> getQuestions(int levelId) async {
    final rows = await _db
        .from('quiz_questions')
        .select()
        .eq('level_id', levelId)
        .order('order_index', ascending: true);
    return rows.map((r) => QuizQuestionRow.fromMap(r)).toList();
  }

  static Future<void> addQuestion(QuizQuestionRow q) async {
    await _db.from('quiz_questions').insert(q.toMap());
  }

  static Future<void> updateQuestion(String id, QuizQuestionRow q) async {
    await _db.from('quiz_questions').update(q.toMap()).eq('id', id);
  }

  static Future<void> deleteQuestion(String id) async {
    await _db.from('quiz_questions').delete().eq('id', id);
  }
}
