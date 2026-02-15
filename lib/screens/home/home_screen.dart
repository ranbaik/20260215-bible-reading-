import 'package:confetti_widget/confetti_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../providers/reading_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/stats_provider.dart';
import 'widgets/daily_reading_card.dart';
import 'widgets/streak_badge.dart';

/// 홈 화면 - 오늘의 읽기 범위 표시
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 2));
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  Future<void> _toggleCompletion() async {
    final today = DateTime.now();
    final normalizedToday = DateTime(today.year, today.month, today.day);
    final planDay = ref.read(todayPlanDayProvider);
    final wasCompleted = ref.read(isTodayCompletedProvider);

    await ref
        .read(readingRecordsProvider.notifier)
        .toggleCompletion(normalizedToday, planDay);

    // 완료 시 축하 애니메이션
    if (!wasCompleted) {
      _confettiController.play();
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final todayReading = ref.watch(todayReadingProvider);
    final isCompleted = ref.watch(isTodayCompletedProvider);
    final isPlanCompleted = ref.watch(isPlanCompletedProvider);
    final stats = ref.watch(progressStatsProvider);
    final weeklyData = ref.watch(weeklyDataProvider);
    final planDay = ref.watch(todayPlanDayProvider);

    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: CustomScrollView(
              slivers: [
                // 앱바
                SliverAppBar(
                  floating: true,
                  title: const Text('매일 성경'),
                  actions: [
                    if (stats.currentStreak > 0)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: StreakBadge(streak: stats.currentStreak),
                      ),
                  ],
                ),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 플랜 완료 메시지
                        if (isPlanCompleted) ...[
                          _buildCompletionBanner(context),
                          const SizedBox(height: 16),
                        ],

                        // Day 표시
                        if (!isPlanCompleted) ...[
                          Center(
                            child: Text(
                              'Day $planDay',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(
                                    color: AppTheme.primaryColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Center(
                            child: Text(
                              '오늘의 읽기 범위',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(color: Colors.grey),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],

                        // 주간 미니 그리드
                        WeeklyMiniGrid(
                          weekDays: weeklyData.days
                              .map((d) => d.completed)
                              .toList(),
                        ),
                        const SizedBox(height: 20),

                        // 진행률 바
                        _buildProgressBar(context, stats),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                ),

                // 읽기 본문 카드 리스트
                todayReading.when(
                  data: (reading) => SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => DailyReadingCard(
                        passage: reading.passages[index],
                        bibleSource: settings.bibleSource,
                        translation: settings.bibleTranslation,
                      ),
                      childCount: reading.passages.length,
                    ),
                  ),
                  loading: () => const SliverToBoxAdapter(
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: CircularProgressIndicator(),
                      ),
                    ),
                  ),
                  error: (e, _) => SliverToBoxAdapter(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Text('플랜을 불러올 수 없습니다: $e'),
                      ),
                    ),
                  ),
                ),

                // 하단 여백
                const SliverToBoxAdapter(
                  child: SizedBox(height: 120),
                ),
              ],
            ),
          ),

          // 축하 Confetti
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [
                AppTheme.primaryColor,
                AppTheme.accentColor,
                AppTheme.streakColor,
                Colors.amber,
                Colors.purple,
              ],
              numberOfParticles: 20,
            ),
          ),
        ],
      ),

      // 읽기 완료 버튼
      floatingActionButton: todayReading.when(
        data: (_) => SizedBox(
          width: MediaQuery.of(context).size.width - 32,
          height: 56,
          child: FloatingActionButton.extended(
            onPressed: _toggleCompletion,
            backgroundColor: isCompleted ? AppTheme.accentColor : AppTheme.primaryColor,
            icon: Icon(
              isCompleted ? Icons.check_circle : Icons.check_circle_outline,
            ),
            label: Text(
              isCompleted ? '읽기 완료!' : '오늘 읽기 완료',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        loading: () => null,
        error: (_, __) => null,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildProgressBar(BuildContext context, ProgressStats stats) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '전체 진행률',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey,
                  ),
            ),
            Text(
              '${(stats.overallProgress * 100).toStringAsFixed(1)}%',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: stats.overallProgress,
            minHeight: 8,
            backgroundColor: Colors.grey.withOpacity(0.2),
            valueColor:
                const AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
          ),
        ),
      ],
    );
  }

  Widget _buildCompletionBanner(BuildContext context) {
    return Card(
      color: AppTheme.accentColor.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              '🎉',
              style: TextStyle(fontSize: 48),
            ),
            const SizedBox(height: 8),
            Text(
              '축하합니다!',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.accentColor,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              '플랜을 모두 완료했습니다.\n새 플랜을 시작해보세요!',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                ref.read(settingsProvider.notifier).resetPlan();
                Navigator.of(context).pushReplacementNamed('/onboarding');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentColor,
              ),
              child: const Text('새 플랜 시작'),
            ),
          ],
        ),
      ),
    );
  }
}
