import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../providers/stats_provider.dart';
import 'widgets/progress_chart.dart';
import 'widgets/weekly_grid.dart';

/// 통계 화면
class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(progressStatsProvider);
    final weeklyData = ref.watch(weeklyDataProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('통계'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 전체 진행률 차트
            ProgressChart(
              progress: stats.overallProgress,
              completedDays: stats.completedDays,
              totalDays: stats.totalDaysInPlan,
            ),
            const SizedBox(height: 24),

            // 연속 기록 & 완료율
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    context,
                    icon: '🔥',
                    label: '현재 연속',
                    value: '${stats.currentStreak}일',
                    color: AppTheme.streakColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    context,
                    icon: '🏆',
                    label: '최장 연속',
                    value: '${stats.longestStreak}일',
                    color: Colors.amber.shade700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    context,
                    icon: '📅',
                    label: '주간 완료율',
                    value: '${(stats.weeklyRate * 100).toStringAsFixed(0)}%',
                    color: AppTheme.primaryColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    context,
                    icon: '📊',
                    label: '월간 완료율',
                    value: '${(stats.monthlyRate * 100).toStringAsFixed(0)}%',
                    color: AppTheme.accentColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // 주간 그리드
            WeeklyGrid(weeklyData: weeklyData),
            const SizedBox(height: 24),

            // 격려 메시지
            _buildEncouragementCard(context, stats),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required String icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(icon, style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEncouragementCard(BuildContext context, ProgressStats stats) {
    String message;
    String emoji;

    if (stats.currentStreak >= 30) {
      emoji = '🎉';
      message = '한 달 연속 읽기 달성! 정말 대단합니다!';
    } else if (stats.currentStreak >= 7) {
      emoji = '💪';
      message = '일주일 연속 읽기! 좋은 습관이 형성되고 있어요!';
    } else if (stats.currentStreak >= 3) {
      emoji = '👍';
      message = '좋은 시작입니다! 계속 이어가세요!';
    } else if (stats.completedDays > 0) {
      emoji = '📖';
      message = '꾸준히 읽어보세요. 작은 시작이 큰 변화를 만듭니다!';
    } else {
      emoji = '🌱';
      message = '오늘부터 시작해보세요! 첫 걸음이 중요합니다.';
    }

    return Card(
      color: AppTheme.primaryColor.withOpacity(0.05),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 32)),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
