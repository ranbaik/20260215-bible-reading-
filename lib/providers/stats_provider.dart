import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/reading_record.dart';
import 'reading_provider.dart';

/// 진도 통계
class ProgressStats {
  final int totalDaysInPlan;
  final int completedDays;
  final int currentStreak;
  final int longestStreak;
  final double weeklyRate;
  final double monthlyRate;
  final Map<DateTime, bool> dailyCompletionMap;

  const ProgressStats({
    required this.totalDaysInPlan,
    required this.completedDays,
    required this.currentStreak,
    required this.longestStreak,
    required this.weeklyRate,
    required this.monthlyRate,
    required this.dailyCompletionMap,
  });

  double get overallProgress =>
      totalDaysInPlan > 0 ? completedDays / totalDaysInPlan : 0.0;

  /// 통계 계산
  static ProgressStats calculate(
      List<ReadingRecord> records, int totalDaysInPlan) {
    final completedRecords = records.where((r) => r.completed).toList();
    final completedDays = completedRecords.length;

    // 날짜별 완료 맵
    final dailyMap = <DateTime, bool>{};
    for (final record in records) {
      final normalized = DateTime(
          record.date.year, record.date.month, record.date.day);
      dailyMap[normalized] = record.completed;
    }

    // 연속 읽기일 (현재 스트릭)
    final currentStreak = _calculateCurrentStreak(dailyMap);

    // 최장 연속 기록
    final longestStreak = _calculateLongestStreak(dailyMap);

    // 최근 7일 완료율
    final weeklyRate = _calculateRate(dailyMap, 7);

    // 최근 30일 완료율
    final monthlyRate = _calculateRate(dailyMap, 30);

    return ProgressStats(
      totalDaysInPlan: totalDaysInPlan,
      completedDays: completedDays,
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      weeklyRate: weeklyRate,
      monthlyRate: monthlyRate,
      dailyCompletionMap: dailyMap,
    );
  }

  /// 현재 연속 읽기일 계산
  static int _calculateCurrentStreak(Map<DateTime, bool> dailyMap) {
    int streak = 0;
    final now = DateTime.now();
    var checkDate = DateTime(now.year, now.month, now.day);

    // 오늘 완료 안 했으면 어제부터 체크
    if (dailyMap[checkDate] != true) {
      checkDate = checkDate.subtract(const Duration(days: 1));
    }

    while (dailyMap[checkDate] == true) {
      streak++;
      checkDate = checkDate.subtract(const Duration(days: 1));
    }

    return streak;
  }

  /// 최장 연속 기록 계산
  static int _calculateLongestStreak(Map<DateTime, bool> dailyMap) {
    if (dailyMap.isEmpty) return 0;

    final sortedDates = dailyMap.entries
        .where((e) => e.value)
        .map((e) => e.key)
        .toList()
      ..sort();

    if (sortedDates.isEmpty) return 0;

    int longest = 1;
    int current = 1;

    for (int i = 1; i < sortedDates.length; i++) {
      if (sortedDates[i].difference(sortedDates[i - 1]).inDays == 1) {
        current++;
        if (current > longest) longest = current;
      } else {
        current = 1;
      }
    }

    return longest;
  }

  /// 최근 N일 완료율 계산
  static double _calculateRate(Map<DateTime, bool> dailyMap, int days) {
    final now = DateTime.now();
    int completed = 0;

    for (int i = 0; i < days; i++) {
      final date = DateTime(now.year, now.month, now.day)
          .subtract(Duration(days: i));
      if (dailyMap[date] == true) completed++;
    }

    return completed / days;
  }
}

/// 주간 완료 데이터 (월-일)
class WeeklyData {
  final List<DayCompletion> days;

  const WeeklyData(this.days);
}

class DayCompletion {
  final DateTime date;
  final bool completed;
  final String dayName;

  const DayCompletion({
    required this.date,
    required this.completed,
    required this.dayName,
  });
}

/// 통계 프로바이더
final progressStatsProvider = Provider<ProgressStats>((ref) {
  final records = ref.watch(readingRecordsProvider);
  final planAsync = ref.watch(currentPlanProvider);

  final totalDays = planAsync.when(
    data: (plan) => plan.totalDays,
    loading: () => 365,
    error: (_, __) => 365,
  );

  return ProgressStats.calculate(records, totalDays);
});

/// 이번 주 완료 데이터
final weeklyDataProvider = Provider<WeeklyData>((ref) {
  final stats = ref.watch(progressStatsProvider);
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  // 이번 주 월요일
  final monday = today.subtract(Duration(days: today.weekday - 1));
  const dayNames = ['월', '화', '수', '목', '금', '토', '일'];

  final days = List.generate(7, (i) {
    final date = monday.add(Duration(days: i));
    return DayCompletion(
      date: date,
      completed: stats.dailyCompletionMap[date] == true,
      dayName: dayNames[i],
    );
  });

  return WeeklyData(days);
});
