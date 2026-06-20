// Logika murni perhitungan XP harian & streak — tanpa dependensi I/O agar
// mudah di-unit-test. Dipakai oleh `UserProgressController.addXp`.

class DailyProgressUpdate {
  /// XP harian setelah penambahan (reset bila ganti hari).
  final int dailyXp;

  /// Jumlah hari beruntun setelah aktivitas ini.
  final int streak;

  /// Sisa "streak freeze" setelah aktivitas ini.
  final int streakFreezes;

  /// True bila sebuah freeze terpakai untuk menyelamatkan streak kali ini.
  final bool freezeUsed;

  const DailyProgressUpdate({
    required this.dailyXp,
    required this.streak,
    required this.streakFreezes,
    this.freezeUsed = false,
  });
}

/// Menghitung XP harian, streak, & sisa streak-freeze berdasarkan HARI KALENDER.
///
/// Aturan streak:
/// - Belum pernah aktif → streak = 1.
/// - Aktivitas di hari yang sama → streak tetap (minimal 1).
/// - Hari berurutan (selisih 1 hari) → streak + 1.
/// - Bolong tepat 1 hari & punya freeze → 1 freeze terpakai, streak lanjut (+1).
/// - Bolong > 1 hari atau tanpa freeze → streak putus, mulai dari 1.
///
/// Streak-freeze didapat +1 setiap streak mencapai kelipatan [freezeEarnEvery]
/// (default 7), dibatasi [maxFreezes] (default 3).
///
/// XP harian di-reset ke [amount] setiap ganti hari, jika tidak ditambahkan.
DailyProgressUpdate computeDailyProgress({
  required DateTime now,
  required DateTime? lastActivity,
  required int currentDailyXp,
  required int currentStreak,
  required int amount,
  int currentFreezes = 0,
  int freezeEarnEvery = 7,
  int maxFreezes = 3,
}) {
  final today = DateTime(now.year, now.month, now.day);
  final lastDay = lastActivity == null
      ? null
      : DateTime(lastActivity.year, lastActivity.month, lastActivity.day);
  final dayGap = lastDay == null ? null : today.difference(lastDay).inDays;
  // dayGap <= 0 → masih hari sama (atau jam mundur). 1 → besoknya.
  final sameDay = dayGap != null && dayGap <= 0;

  final dailyXp = sameDay ? currentDailyXp + amount : amount;

  int streak;
  int freezes = currentFreezes;
  var freezeUsed = false;

  if (lastDay == null) {
    streak = 1;
  } else if (sameDay) {
    streak = currentStreak == 0 ? 1 : currentStreak;
  } else if (dayGap == 1) {
    streak = currentStreak + 1;
  } else if (dayGap == 2 && freezes > 0) {
    // Bolong tepat 1 hari → pakai 1 freeze untuk menyelamatkan streak.
    freezes -= 1;
    freezeUsed = true;
    streak = currentStreak + 1;
  } else {
    streak = 1;
  }

  // Hadiah freeze saat streak baru menyentuh kelipatan freezeEarnEvery.
  if (!sameDay &&
      streak > currentStreak &&
      freezeEarnEvery > 0 &&
      streak % freezeEarnEvery == 0 &&
      freezes < maxFreezes) {
    freezes += 1;
  }

  return DailyProgressUpdate(
    dailyXp: dailyXp,
    streak: streak,
    streakFreezes: freezes,
    freezeUsed: freezeUsed,
  );
}
