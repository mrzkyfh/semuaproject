import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/supabase_service.dart';
import 'user_progress_provider.dart';

class LocalQuizLevelProgressController extends Notifier<Map<int, int>> {
  @override
  Map<int, int> build() => {};

  void saveStars(int levelId, int stars) {
    state = {
      ...state,
      levelId: _bestStars(state[levelId] ?? 0, stars),
    };
  }
}

final localQuizLevelProgressProvider =
    NotifierProvider<LocalQuizLevelProgressController, Map<int, int>>(
  LocalQuizLevelProgressController.new,
);

// Map of levelId -> stars (0-3)
final quizLevelProgressProvider =
    FutureProvider<Map<int, int>>((ref) async {
  final localProgress = ref.watch(localQuizLevelProgressProvider);
  final user = ref.watch(currentUserProvider);
  if (user == null) return localProgress;

  final rows = await SupabaseService.getQuizLevelProgress(user.id);
  final remoteProgress = {
    for (final row in rows)
      (row['level_id'] as int): (row['stars'] as int? ?? 0),
  };

  return {
    ...remoteProgress,
    for (final entry in localProgress.entries)
      entry.key: _bestStars(remoteProgress[entry.key] ?? 0, entry.value),
  };
});

void saveLocalQuizStars(WidgetRef ref, int levelId, int stars) {
  ref.read(localQuizLevelProgressProvider.notifier).saveStars(levelId, stars);
}

int _bestStars(int currentStars, int nextStars) {
  return currentStars > nextStars ? currentStars : nextStars;
}

// XP earned per star count
int xpForStars(int stars) {
  switch (stars) {
    case 1:
      return 50;
    case 2:
      return 100;
    case 3:
      return 150;
    default:
      return 0;
  }
}
