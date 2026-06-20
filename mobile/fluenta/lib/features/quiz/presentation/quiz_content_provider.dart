import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/cache_service.dart';
import '../../../core/services/supabase_service.dart';
import '../../admin/data/admin_models.dart';
import '../data/quiz_data.dart';
import '../data/quiz_level_model.dart';

/// Daftar level kuis untuk user.
///
/// Dibaca dari tabel Supabase (`quiz_levels` + `quiz_questions`) yang dikelola
/// lewat panel admin. Bila tabel masih kosong (belum di-seed), otomatis pakai
/// data bawaan [QuizData.getLevels] agar aplikasi tetap berjalan.
final quizContentProvider =
    FutureProvider.autoDispose<List<QuizLevel>>((ref) async {
  // Coba dari server (di-cache untuk offline); bila gagal & tak ada cache,
  // pakai data bawaan agar app tetap jalan.
  final List<Map<String, dynamic>> levelRows;
  final List<Map<String, dynamic>> questionRows;
  try {
    levelRows = await CacheService.fetchListCached(
      'cache_quiz_levels',
      SupabaseService.getQuizContentLevels,
    );
    if (levelRows.isEmpty) return QuizData.getLevels();
    questionRows = await CacheService.fetchListCached(
      'cache_quiz_questions',
      SupabaseService.getAllQuizQuestions,
    );
  } catch (_) {
    return QuizData.getLevels();
  }

  // Kelompokkan soal per level (hindari query N+1).
  final questionsByLevel = <int, List<QuizQuestion>>{};
  for (final row in questionRows) {
    final q = QuizQuestionRow.fromMap(row);
    (questionsByLevel[q.levelId] ??= []).add(
      QuizQuestion(
        question: q.question,
        options: q.options,
        correctAnswerIndex: q.correctAnswerIndex,
        explanation: q.explanation,
        difficulty: q.difficulty,
        type: q.type,
      ),
    );
  }

  return levelRows.map((row) {
    final level = QuizLevelRow.fromMap(row);
    final questions = questionsByLevel[level.id] ?? const [];
    return QuizLevel(
      id: level.id,
      title: level.title,
      description: level.description,
      totalQuestions: questions.length,
      category: level.category,
      questions: questions,
      isLocked: level.isLocked,
    );
  }).toList();
});
