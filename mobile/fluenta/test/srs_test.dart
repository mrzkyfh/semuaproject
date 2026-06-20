import 'package:flutter_test/flutter_test.dart';
import 'package:fluenta/core/domain/srs.dart';

void main() {
  final now = DateTime(2026, 6, 19, 10, 0);

  test('initialSrs jatuh tempo sekarang', () {
    final s = initialSrs(now);
    expect(s.repetitions, 0);
    expect(s.intervalDays, 0);
    expect(s.nextReviewAt, now);
  });

  group('computeSrs', () {
    test('jawaban "again" → reset, jadwal besok', () {
      final s = computeSrs(
        grade: ReviewGrade.again,
        repetitions: 5,
        intervalDays: 30,
        ease: 2.5,
        now: now,
      );
      expect(s.repetitions, 0);
      expect(s.intervalDays, 1);
      expect(s.nextReviewAt, DateTime(2026, 6, 20));
      expect(s.ease, greaterThanOrEqualTo(1.3));
    });

    test('review pertama yang benar → interval 1 hari', () {
      final s = computeSrs(
        grade: ReviewGrade.good,
        repetitions: 0,
        intervalDays: 0,
        ease: 2.5,
        now: now,
      );
      expect(s.repetitions, 1);
      expect(s.intervalDays, 1);
    });

    test('review kedua yang benar → interval 6 hari', () {
      final s = computeSrs(
        grade: ReviewGrade.good,
        repetitions: 1,
        intervalDays: 1,
        ease: 2.5,
        now: now,
      );
      expect(s.repetitions, 2);
      expect(s.intervalDays, 6);
    });

    test('review ketiga dst → interval = interval * ease', () {
      final s = computeSrs(
        grade: ReviewGrade.good,
        repetitions: 2,
        intervalDays: 6,
        ease: 2.5,
        now: now,
      );
      expect(s.repetitions, 3);
      expect(s.intervalDays, (6 * 2.5).round()); // 15
    });

    test('"easy" menaikkan ease, "again" menurunkan', () {
      final easy = computeSrs(
        grade: ReviewGrade.easy,
        repetitions: 2,
        intervalDays: 6,
        ease: 2.5,
        now: now,
      );
      expect(easy.ease, greaterThan(2.5));

      final again = computeSrs(
        grade: ReviewGrade.again,
        repetitions: 2,
        intervalDays: 6,
        ease: 2.5,
        now: now,
      );
      expect(again.ease, lessThan(2.5));
    });

    test('ease tidak pernah di bawah 1.3', () {
      var ease = 1.3;
      for (var i = 0; i < 10; i++) {
        final s = computeSrs(
          grade: ReviewGrade.again,
          repetitions: 0,
          intervalDays: 1,
          ease: ease,
          now: now,
        );
        ease = s.ease;
      }
      expect(ease, greaterThanOrEqualTo(1.3));
    });
  });
}
