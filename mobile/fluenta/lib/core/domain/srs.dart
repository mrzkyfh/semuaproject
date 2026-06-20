// Spaced Repetition System (SRS) — varian SM-2 yang disederhanakan.
//
// Murni & tanpa I/O agar mudah di-unit-test. Dipakai untuk menjadwalkan ulang
// kata di "Kata-kataku" berdasarkan seberapa baik user mengingatnya.

/// Kualitas jawaban saat review.
/// - again  (q≈1): lupa → ulang dari awal.
/// - good   (q≈4): ingat dengan usaha.
/// - easy   (q≈5): langsung ingat.
enum ReviewGrade { again, good, easy }

class SrsState {
  /// Berapa kali berturut-turut dijawab "ingat".
  final int repetitions;

  /// Jeda hari hingga review berikutnya.
  final int intervalDays;

  /// Faktor kemudahan (≥ 1.3).
  final double ease;

  /// Estimasi penguasaan 0.0–1.0 (untuk progres UI).
  final double mastery;

  /// Kapan item ini jatuh tempo direview lagi.
  final DateTime nextReviewAt;

  const SrsState({
    required this.repetitions,
    required this.intervalDays,
    required this.ease,
    required this.mastery,
    required this.nextReviewAt,
  });
}

const double _minEase = 1.3;
const double _defaultEase = 2.5;

/// State awal untuk kata yang baru disimpan (jatuh tempo sekarang).
SrsState initialSrs(DateTime now) => SrsState(
      repetitions: 0,
      intervalDays: 0,
      ease: _defaultEase,
      mastery: 0,
      nextReviewAt: now,
    );

int _qualityOf(ReviewGrade grade) => switch (grade) {
      ReviewGrade.again => 1,
      ReviewGrade.good => 4,
      ReviewGrade.easy => 5,
    };

/// Menghitung jadwal berikutnya setelah user menilai sebuah kartu.
SrsState computeSrs({
  required ReviewGrade grade,
  required int repetitions,
  required int intervalDays,
  required double ease,
  required DateTime now,
}) {
  final q = _qualityOf(grade);

  int newReps;
  int newInterval;

  if (q < 3) {
    // Lupa → ulang besok, reset hitungan.
    newReps = 0;
    newInterval = 1;
  } else {
    newReps = repetitions + 1;
    if (newReps == 1) {
      newInterval = 1;
    } else if (newReps == 2) {
      newInterval = 6;
    } else {
      newInterval = (intervalDays * ease).round();
    }
  }

  // Penyesuaian ease ala SM-2 (dibatasi minimum).
  final newEase =
      (ease + (0.1 - (5 - q) * (0.08 + (5 - q) * 0.02))).clamp(_minEase, 3.0);

  // Mastery sederhana: makin panjang interval makin tinggi (cap 21 hari → 1.0).
  final mastery = (newInterval / 21).clamp(0.0, 1.0).toDouble();

  return SrsState(
    repetitions: newReps,
    intervalDays: newInterval,
    ease: newEase.toDouble(),
    mastery: mastery,
    nextReviewAt: DateTime(now.year, now.month, now.day)
        .add(Duration(days: newInterval)),
  );
}
