import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/admin_models.dart';
import '../data/admin_service.dart';

/// Role user yang sedang login. Dipakai untuk menampilkan/menyembunyikan
/// pintu masuk panel admin dan menjaga route /admin.
final currentRoleProvider = FutureProvider<String>((ref) async {
  return AdminService.currentRole();
});

/// True bila user yang login adalah admin.
final isAdminProvider = FutureProvider<bool>((ref) async {
  final role = await ref.watch(currentRoleProvider.future);
  return role == 'admin';
});

final adminStatsProvider = FutureProvider.autoDispose<AdminStats>((ref) async {
  return AdminService.getStats();
});

final adminUsersProvider =
    FutureProvider.autoDispose<List<AdminUserRow>>((ref) async {
  return AdminService.getUsers();
});

final adminWordsProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  return AdminService.getWords();
});

final quizLevelsProvider =
    FutureProvider.autoDispose<List<QuizLevelRow>>((ref) async {
  return AdminService.getLevels();
});

final quizQuestionsProvider = FutureProvider.autoDispose
    .family<List<QuizQuestionRow>, int>((ref, levelId) async {
  return AdminService.getQuestions(levelId);
});
