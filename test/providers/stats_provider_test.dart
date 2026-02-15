import 'package:flutter_test/flutter_test.dart';
import 'package:daily_bible_reading/providers/stats_provider.dart';
import 'package:daily_bible_reading/models/reading_record.dart';

void main() {
  group('ProgressStats', () {
    test('빈 기록에서 통계 계산', () {
      final stats = ProgressStats.calculate([], 365);

      expect(stats.completedDays, 0);
      expect(stats.currentStreak, 0);
      expect(stats.longestStreak, 0);
      expect(stats.overallProgress, 0.0);
    });

    test('완료된 기록으로 진행률 계산', () {
      final records = List.generate(10, (i) {
        return ReadingRecord(
          date: DateTime(2025, 1, i + 1),
          planDay: i + 1,
          completed: true,
          completedAt: DateTime(2025, 1, i + 1, 20, 0),
        );
      });

      final stats = ProgressStats.calculate(records, 365);

      expect(stats.completedDays, 10);
      expect(stats.overallProgress, closeTo(10 / 365, 0.001));
      expect(stats.longestStreak, 10);
    });

    test('연속 읽기 중간 끊김', () {
      final records = [
        ReadingRecord(
            date: DateTime(2025, 1, 1),
            planDay: 1,
            completed: true,
            completedAt: DateTime(2025, 1, 1)),
        ReadingRecord(
            date: DateTime(2025, 1, 2),
            planDay: 2,
            completed: true,
            completedAt: DateTime(2025, 1, 2)),
        // Day 3 건너뜀
        ReadingRecord(
            date: DateTime(2025, 1, 4),
            planDay: 4,
            completed: true,
            completedAt: DateTime(2025, 1, 4)),
        ReadingRecord(
            date: DateTime(2025, 1, 5),
            planDay: 5,
            completed: true,
            completedAt: DateTime(2025, 1, 5)),
        ReadingRecord(
            date: DateTime(2025, 1, 6),
            planDay: 6,
            completed: true,
            completedAt: DateTime(2025, 1, 6)),
      ];

      final stats = ProgressStats.calculate(records, 365);

      expect(stats.completedDays, 5);
      expect(stats.longestStreak, 3); // 4, 5, 6일 연속
    });

    test('미완료 기록 제외', () {
      final records = [
        ReadingRecord(
            date: DateTime(2025, 1, 1),
            planDay: 1,
            completed: true,
            completedAt: DateTime(2025, 1, 1)),
        ReadingRecord(
            date: DateTime(2025, 1, 2),
            planDay: 2,
            completed: false),
        ReadingRecord(
            date: DateTime(2025, 1, 3),
            planDay: 3,
            completed: true,
            completedAt: DateTime(2025, 1, 3)),
      ];

      final stats = ProgressStats.calculate(records, 365);

      expect(stats.completedDays, 2);
    });
  });

  group('날짜 계산', () {
    test('planDay 계산 로직', () {
      final startDate = DateTime(2025, 1, 1);
      final today = DateTime(2025, 1, 15);
      final daysPassed = DateTime(today.year, today.month, today.day)
          .difference(
              DateTime(startDate.year, startDate.month, startDate.day))
          .inDays;
      final planDay = (daysPassed % 365) + 1;

      expect(planDay, 15);
    });

    test('planDay 순환 (366일째)', () {
      final startDate = DateTime(2025, 1, 1);
      final today = DateTime(2026, 1, 1); // 365일 후
      final daysPassed = DateTime(today.year, today.month, today.day)
          .difference(
              DateTime(startDate.year, startDate.month, startDate.day))
          .inDays;
      final planDay = (daysPassed % 365) + 1;

      expect(planDay, 1); // 다시 Day 1
    });
  });
}
