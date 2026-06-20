// Sistem pencapaian (badge) — murni dihitung dari progres user, tanpa tabel
// khusus. Dipakai di layar Profil untuk mendorong retensi.

import '../models/user_progress_model.dart';

enum AchievementTier { streak, xp, level, words }

class Achievement {
  final String id;
  final String title;
  final String description;
  final AchievementTier tier;

  /// Nilai progres yang dibutuhkan (mis. 7 hari streak, 1000 XP).
  final int target;

  /// Nilai progres user saat ini terhadap [target].
  final int current;

  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.tier,
    required this.target,
    required this.current,
  });

  bool get unlocked => current >= target;

  /// 0.0–1.0 menuju terbuka.
  double get progress =>
      target <= 0 ? 1.0 : (current / target).clamp(0.0, 1.0);
}

/// Menghasilkan daftar pencapaian beserta status terbuka/terkunci.
List<Achievement> computeAchievements(UserProgressModel p) {
  return [
    Achievement(
      id: 'first_step',
      title: 'Langkah Pertama',
      description: 'Dapatkan XP pertamamu',
      tier: AchievementTier.xp,
      target: 1,
      current: p.xp,
    ),
    Achievement(
      id: 'streak_3',
      title: 'Mulai Konsisten',
      description: 'Pertahankan streak 3 hari',
      tier: AchievementTier.streak,
      target: 3,
      current: p.streakDays,
    ),
    Achievement(
      id: 'streak_7',
      title: 'Seminggu Penuh',
      description: 'Pertahankan streak 7 hari',
      tier: AchievementTier.streak,
      target: 7,
      current: p.streakDays,
    ),
    Achievement(
      id: 'streak_30',
      title: 'Tak Terbendung',
      description: 'Pertahankan streak 30 hari',
      tier: AchievementTier.streak,
      target: 30,
      current: p.streakDays,
    ),
    Achievement(
      id: 'words_50',
      title: 'Kolektor Kata',
      description: 'Pelajari 50 kata',
      tier: AchievementTier.words,
      target: 50,
      current: p.totalWordsLearned,
    ),
    Achievement(
      id: 'level_5',
      title: 'Naik Kelas',
      description: 'Capai level 5',
      tier: AchievementTier.level,
      target: 5,
      current: p.level,
    ),
    Achievement(
      id: 'xp_1000',
      title: 'Pemburu XP',
      description: 'Kumpulkan 1000 XP',
      tier: AchievementTier.xp,
      target: 1000,
      current: p.xp,
    ),
  ];
}
