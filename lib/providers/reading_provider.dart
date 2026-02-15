import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/reading_plan.dart';
import '../models/reading_record.dart';
import '../services/hive_service.dart';
import '../services/plan_loader.dart';
import 'settings_provider.dart';

/// 현재 선택된 플랜 로드
final currentPlanProvider = FutureProvider<ReadingPlan>((ref) async {
  final settings = ref.watch(settingsProvider);
  return await PlanLoader.loadPlan(settings.selectedPlanId);
});

/// 오늘의 플랜 Day 번호 계산 (1-based)
final todayPlanDayProvider = Provider<int>((ref) {
  final settings = ref.watch(settingsProvider);
  final planAsync = ref.watch(currentPlanProvider);

  final startDate = settings.planStartDate;
  if (startDate == null) return 1;

  final today = DateTime.now();
  final daysPassed = DateTime(today.year, today.month, today.day)
      .difference(DateTime(startDate.year, startDate.month, startDate.day))
      .inDays;

  final totalDays = planAsync.whenData((plan) => plan.totalDays).value ?? 365;
  return (daysPassed % totalDays) + 1;
});

/// 오늘의 읽기 분량
final todayReadingProvider = Provider<AsyncValue<DailyReading>>((ref) {
  final planAsync = ref.watch(currentPlanProvider);
  final planDay = ref.watch(todayPlanDayProvider);

  return planAsync.when(
    data: (plan) => AsyncValue.data(plan.getReadingForDay(planDay)),
    loading: () => const AsyncValue.loading(),
    error: (e, st) => AsyncValue.error(e, st),
  );
});

/// 특정 날짜의 읽기 분량
final dayReadingProvider =
    Provider.family<AsyncValue<DailyReading>, int>((ref, day) {
  final planAsync = ref.watch(currentPlanProvider);

  return planAsync.when(
    data: (plan) => AsyncValue.data(plan.getReadingForDay(day)),
    loading: () => const AsyncValue.loading(),
    error: (e, st) => AsyncValue.error(e, st),
  );
});

/// 플랜 완료 여부
final isPlanCompletedProvider = Provider<bool>((ref) {
  final settings = ref.watch(settingsProvider);
  final planAsync = ref.watch(currentPlanProvider);

  if (settings.planStartDate == null) return false;

  return planAsync.when(
    data: (plan) {
      final today = DateTime.now();
      final daysPassed = DateTime(today.year, today.month, today.day)
          .difference(DateTime(
              settings.planStartDate!.year,
              settings.planStartDate!.month,
              settings.planStartDate!.day))
          .inDays;
      return daysPassed >= plan.totalDays;
    },
    loading: () => false,
    error: (_, __) => false,
  );
});

/// 읽기 기록 상태 관리
class ReadingRecordsNotifier extends StateNotifier<List<ReadingRecord>> {
  ReadingRecordsNotifier() : super(HiveService.getAllRecords());

  /// 읽기 완료/취소 토글
  Future<void> toggleCompletion(DateTime date, int planDay) async {
    final existing = HiveService.getRecord(date);

    if (existing != null && existing.completed) {
      // 완료 취소
      final record = ReadingRecord(
        date: date,
        planDay: planDay,
        completed: false,
        completedAt: null,
      );
      await HiveService.saveRecord(record);
    } else {
      // 완료 처리
      final record = ReadingRecord(
        date: date,
        planDay: planDay,
        completed: true,
        completedAt: DateTime.now(),
      );
      await HiveService.saveRecord(record);
    }

    // 상태 갱신
    state = HiveService.getAllRecords();
  }

  /// 특정 날짜 완료 여부
  bool isCompleted(DateTime date) {
    final record = HiveService.getRecord(date);
    return record?.completed ?? false;
  }

  /// 상태 새로고침
  void refresh() {
    state = HiveService.getAllRecords();
  }
}

/// 읽기 기록 프로바이더
final readingRecordsProvider =
    StateNotifierProvider<ReadingRecordsNotifier, List<ReadingRecord>>((ref) {
  return ReadingRecordsNotifier();
});

/// 오늘 완료 여부 프로바이더
final isTodayCompletedProvider = Provider<bool>((ref) {
  final records = ref.watch(readingRecordsProvider);
  final today = DateTime.now();
  final todayNormalized = DateTime(today.year, today.month, today.day);

  return records.any((r) =>
      r.date.year == todayNormalized.year &&
      r.date.month == todayNormalized.month &&
      r.date.day == todayNormalized.day &&
      r.completed);
});
