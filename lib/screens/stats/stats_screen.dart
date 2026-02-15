import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../providers/stats_provider.dart';
import 'widgets/progress_chart.dart';
import 'widgets/weekly_grid.dart';

/// 통계 화면 - Premium Design
class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(progressStatsProvider);
    final weeklyData = ref.watch(weeklyDataProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // 그라디언트 헤더
          SliverToBoxAdapter(
            child: _buildHeader(context, stats),
          ),

          // 전체 진행률 차트
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: ProgressChart(
                progress: stats.overallProgress,
                completedDays: stats.completedDays,
                totalDays: stats.totalDaysInPlan,
              ),
            ),
          ),

          // 연속 기록 & 완료율
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          context,
                          icon: Icons.local_fire_department_rounded,
                          iconGradient: AppTheme.streakGradient,
                          label: '현재 연속',
                          value: '${stats.currentStreak}일',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildStatCard(
                          context,
                          icon: Icons.emoji_events_rounded,
                          iconGradient: AppTheme.warmGradient,
                          label: '최장 연속',
                          value: '${stats.longestStreak}일',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          context,
                          icon: Icons.date_range_rounded,
                          iconGradient: AppTheme.primaryGradient,
                          label: '주간 완료율',
                          value: '${(stats.weeklyRate * 100).toStringAsFixed(0)}%',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildStatCard(
                          context,
                          icon: Icons.insights_rounded,
                          iconGradient: AppTheme.successGradient,
                          label: '월간 완료율',
                          value: '${(stats.monthlyRate * 100).toStringAsFixed(0)}%',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // 주간 그리드
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: WeeklyGrid(weeklyData: weeklyData),
            ),
          ),

          // 격려 메시지
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              child: _buildEncouragementCard(context, stats),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, ProgressStats stats) {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
          child: Column(
            children: [
              const Text(
                '나의 통계',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildHeaderStat(
                    '${stats.completedDays}',
                    '완료',
                    Icons.check_circle_outline_rounded,
                  ),
                  Container(
                    width: 1,
                    height: 36,
                    color: Colors.white.withValues(alpha: 0.25),
                  ),
                  _buildHeaderStat(
                    '${stats.totalDaysInPlan - stats.completedDays}',
                    '남은 날',
                    Icons.schedule_rounded,
                  ),
                  Container(
                    width: 1,
                    height: 36,
                    color: Colors.white.withValues(alpha: 0.25),
                  ),
                  _buildHeaderStat(
                    '${(stats.overallProgress * 100).toStringAsFixed(0)}%',
                    '진행률',
                    Icons.pie_chart_rounded,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderStat(String value, String label, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white.withValues(alpha: 0.8), size: 20),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.7),
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required IconData icon,
    required LinearGradient iconGradient,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: iconGradient,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          const SizedBox(height: 14),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontSize: 24,
                  letterSpacing: -0.5,
                ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: Colors.grey.shade500,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEncouragementCard(BuildContext context, ProgressStats stats) {
    String message;
    String emoji;
    LinearGradient gradient;

    if (stats.currentStreak >= 30) {
      emoji = '🎉';
      message = '한 달 연속 읽기 달성! 정말 대단합니다!';
      gradient = AppTheme.streakGradient;
    } else if (stats.currentStreak >= 7) {
      emoji = '💪';
      message = '일주일 연속 읽기! 좋은 습관이 형성되고 있어요!';
      gradient = AppTheme.successGradient;
    } else if (stats.currentStreak >= 3) {
      emoji = '👍';
      message = '좋은 시작입니다! 계속 이어가세요!';
      gradient = AppTheme.primaryGradient;
    } else if (stats.completedDays > 0) {
      emoji = '📖';
      message = '꾸준히 읽어보세요. 작은 시작이 큰 변화를 만듭니다!';
      gradient = AppTheme.primaryGradient;
    } else {
      emoji = '🌱';
      message = '오늘부터 시작해보세요! 첫 걸음이 중요합니다.';
      gradient = AppTheme.warmGradient;
    }

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            gradient.colors.first.withValues(alpha: 0.08),
            gradient.colors.last.withValues(alpha: 0.04),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: gradient.colors.first.withValues(alpha: 0.15),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: gradient.colors.first.withValues(alpha: 0.15),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: Text(emoji, style: const TextStyle(fontSize: 26)),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                    letterSpacing: -0.2,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
