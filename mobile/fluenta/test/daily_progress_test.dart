import 'package:flutter_test/flutter_test.dart';
import 'package:fluenta/core/domain/daily_progress.dart';

void main() {
  final now = DateTime(2026, 6, 19, 10, 0);

  group('computeDailyProgress — streak', () {
    test('aktivitas pertama kali → streak 1', () {
      final r = computeDailyProgress(
        now: now,
        lastActivity: null,
        currentDailyXp: 0,
        currentStreak: 0,
        amount: 50,
      );
      expect(r.streak, 1);
      expect(r.dailyXp, 50);
    });

    test('aktivitas di hari yang sama → streak tetap, XP bertambah', () {
      final r = computeDailyProgress(
        now: now,
        lastActivity: DateTime(2026, 6, 19, 8, 0), // pagi, hari sama
        currentDailyXp: 50,
        currentStreak: 3,
        amount: 30,
      );
      expect(r.streak, 3);
      expect(r.dailyXp, 80);
    });

    test('hari berurutan → streak + 1, XP harian reset', () {
      final r = computeDailyProgress(
        now: now,
        lastActivity: DateTime(2026, 6, 18, 22, 0), // kemarin
        currentDailyXp: 500,
        currentStreak: 3,
        amount: 40,
      );
      expect(r.streak, 4);
      expect(r.dailyXp, 40);
    });

    test('jeda lebih dari 1 hari → streak reset ke 1 (bukan terus bertambah)',
        () {
      final r = computeDailyProgress(
        now: now,
        lastActivity: DateTime(2026, 6, 15, 9, 0), // 4 hari lalu
        currentDailyXp: 300,
        currentStreak: 10,
        amount: 20,
      );
      expect(r.streak, 1);
      expect(r.dailyXp, 20);
    });

    test('selisih malam→pagi tetap dihitung sebagai hari berurutan', () {
      final r = computeDailyProgress(
        now: DateTime(2026, 6, 19, 1, 0), // dini hari
        lastActivity: DateTime(2026, 6, 18, 23, 30), // <2 jam lalu, beda hari
        currentDailyXp: 100,
        currentStreak: 5,
        amount: 10,
      );
      // Beda hari kalender → streak +1 walau selisih jam < 24.
      expect(r.streak, 6);
      expect(r.dailyXp, 10);
    });

    test('jam mundur (clock skew) tidak menggandakan streak', () {
      final r = computeDailyProgress(
        now: DateTime(2026, 6, 19, 7, 0),
        lastActivity: DateTime(2026, 6, 19, 9, 0), // "masa depan" di hari sama
        currentDailyXp: 20,
        currentStreak: 2,
        amount: 10,
      );
      expect(r.streak, 2);
      expect(r.dailyXp, 30);
    });
  });

  group('computeDailyProgress — streak freeze', () {
    test('bolong 1 hari & punya freeze → freeze terpakai, streak lanjut', () {
      final r = computeDailyProgress(
        now: now, // 2026-06-19
        lastActivity: DateTime(2026, 6, 17, 10, 0), // 2 hari lalu (bolong 1 hari)
        currentDailyXp: 100,
        currentStreak: 5,
        currentFreezes: 2,
        amount: 30,
      );
      expect(r.streak, 6);
      expect(r.streakFreezes, 1);
      expect(r.freezeUsed, true);
    });

    test('bolong 1 hari tanpa freeze → streak putus', () {
      final r = computeDailyProgress(
        now: now,
        lastActivity: DateTime(2026, 6, 17, 10, 0),
        currentDailyXp: 100,
        currentStreak: 5,
        currentFreezes: 0,
        amount: 30,
      );
      expect(r.streak, 1);
      expect(r.streakFreezes, 0);
      expect(r.freezeUsed, false);
    });

    test('bolong > 1 hari → freeze tidak menyelamatkan, streak reset', () {
      final r = computeDailyProgress(
        now: now,
        lastActivity: DateTime(2026, 6, 15, 10, 0), // bolong 3 hari
        currentDailyXp: 100,
        currentStreak: 9,
        currentFreezes: 3,
        amount: 30,
      );
      expect(r.streak, 1);
      expect(r.streakFreezes, 3); // freeze tetap utuh
    });

    test('mencapai streak kelipatan 7 → dapat +1 freeze (maks 3)', () {
      final r = computeDailyProgress(
        now: now,
        lastActivity: DateTime(2026, 6, 18, 10, 0), // kemarin → streak +1
        currentDailyXp: 100,
        currentStreak: 6, // jadi 7
        currentFreezes: 1,
        amount: 30,
      );
      expect(r.streak, 7);
      expect(r.streakFreezes, 2);
    });

    test('hadiah freeze tidak melebihi batas maksimum', () {
      final r = computeDailyProgress(
        now: now,
        lastActivity: DateTime(2026, 6, 18, 10, 0),
        currentDailyXp: 100,
        currentStreak: 13, // jadi 14 (kelipatan 7)
        currentFreezes: 3, // sudah maksimum
        amount: 30,
      );
      expect(r.streak, 14);
      expect(r.streakFreezes, 3);
    });
  });
}
