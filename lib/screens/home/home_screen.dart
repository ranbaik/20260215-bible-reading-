import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../providers/reading_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/stats_provider.dart';
import 'widgets/daily_reading_card.dart';
import 'widgets/streak_badge.dart';

/// 홈 화면 - 프리미엄 디자인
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
        ConfettiController(duration: const Duration(seconds: 3));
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
          CustomScrollView(
            slivers: [
              // 그라디언트 헤더
              SliverToBoxAdapter(
                child: _buildGradientHeader(
                    context, planDay, stats, isCompleted, isPlanCompleted),
              ),

              // 주간 미니 그리드
              SliverToBoxAdapter(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: _buildWeeklyCard(context, weeklyData),
                ),
              ),

              // 섹션 타이틀
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 4),
                  child: Row(
                    children: [
                      Container(
                        width: 4,
                        height: 20,
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '오늘의 말씀',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.3,
                                ),
                      ),
                    ],
                  ),
                ),
              ),

              // 플랜 완료 배너
              if (isPlanCompleted)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _buildCompletionBanner(context),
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
                      index: index,
                    ),
                    childCount: reading.passages.length,
                  ),
                ),
                loading: () => const SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(48),
                      child: CircularProgressIndicator(),
                    ),
                  ),
                ),
                error: (e, _) => SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Center(child: Text('플랜을 불러올 수 없습니다')),
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 120)),
            ],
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
                AppTheme.goldColor,
                Colors.purple,
                Colors.pink,
              ],
              numberOfParticles: 30,
            ),
          ),
        ],
      ),

      // 읽기 완료 버튼
      floatingActionButton: todayReading.when(
        data: (_) => _buildCompletionButton(context, isCompleted),
        loading: () => null,
        error: (_, __) => null,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildGradientHeader(BuildContext context, int planDay,
      ProgressStats stats, bool isCompleted, bool isPlanCompleted) {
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
              // 상단 바
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    '매일 성경',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  if (stats.currentStreak > 0)
                    StreakBadge(streak: stats.currentStreak),
                ],
              ),
              const SizedBox(height: 24),

              // Day 원형 배지
              if (!isPlanCompleted) ...[
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.15),
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.3), width: 2),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'DAY',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 2,
                        ),
                      ),
                      Text(
                        '$planDay',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          height: 1.1,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _buildProgressBar(context, stats),
              ],
            ],
          ),
        ),
      ),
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
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.8),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              '${(stats.overallProgress * 100).toStringAsFixed(1)}%',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: stats.overallProgress,
            minHeight: 10,
            backgroundColor: Colors.white.withValues(alpha: 0.2),
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
          ),
        ),
      ],
    );
  }

  Widget _buildWeeklyCard(BuildContext context, WeeklyData weeklyData) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '이번 주',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
          ),
          const SizedBox(height: 14),
          WeeklyMiniGrid(
            weekDays: weeklyData.days.map((d) => d.completed).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletionButton(BuildContext context, bool isCompleted) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: SizedBox(
        width: double.infinity,
        height: 60,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          decoration: BoxDecoration(
            gradient: isCompleted
                ? AppTheme.successGradient
                : AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: (isCompleted
                        ? AppTheme.accentColor
                        : AppTheme.primaryColor)
                    .withValues(alpha: 0.35),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: _toggleCompletion,
              borderRadius: BorderRadius.circular(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isCompleted
                        ? Icons.check_circle_rounded
                        : Icons.circle_outlined,
                    color: Colors.white,
                    size: 26,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    isCompleted ? '읽기 완료!' : '오늘 읽기 완료하기',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCompletionBanner(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppTheme.warmGradient,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const Text('🎉', style: TextStyle(fontSize: 56)),
          const SizedBox(height: 12),
          Text(
            '축하합니다!',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppTheme.streakColor,
                ),
          ),
          const SizedBox(height: 8),
          const Text(
            '플랜을 모두 완료했습니다.\n새 플랜을 시작해보세요!',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              ref.read(settingsProvider.notifier).resetPlan();
              Navigator.of(context).pushReplacementNamed('/onboarding');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.streakColor,
            ),
            child: const Text('새 플랜 시작'),
          ),
        ],
      ),
    );
  }
}
