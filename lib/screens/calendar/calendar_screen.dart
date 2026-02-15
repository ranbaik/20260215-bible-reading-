import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../core/theme.dart';
import '../../providers/reading_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/stats_provider.dart';
import '../../services/bible_link_service.dart';

/// 플랜 캘린더 화면
class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final stats = ref.watch(progressStatsProvider);
    final startDate = settings.planStartDate ?? DateTime.now();
    final planAsync = ref.watch(currentPlanProvider);

    final lastDay = planAsync.when(
      data: (plan) => startDate.add(Duration(days: plan.totalDays)),
      loading: () => startDate.add(const Duration(days: 365)),
      error: (_, __) => startDate.add(const Duration(days: 365)),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('캘린더'),
      ),
      body: Column(
        children: [
          TableCalendar(
            firstDay: startDate,
            lastDay: lastDay,
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            calendarFormat: CalendarFormat.month,
            startingDayOfWeek: StartingDayOfWeek.monday,
            locale: 'ko_KR',
            headerStyle: const HeaderStyle(
              formatButtonVisible: false,
              titleCentered: true,
              titleTextStyle: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            calendarStyle: CalendarStyle(
              outsideDaysVisible: false,
              todayDecoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
              selectedDecoration: const BoxDecoration(
                color: AppTheme.primaryColor,
                shape: BoxShape.circle,
              ),
              markerDecoration: const BoxDecoration(
                color: AppTheme.accentColor,
                shape: BoxShape.circle,
              ),
              markersMaxCount: 1,
              markerSize: 6,
              markerMargin: const EdgeInsets.symmetric(horizontal: 0.5),
            ),
            calendarBuilders: CalendarBuilders(
              markerBuilder: (context, date, events) {
                final normalizedDate =
                    DateTime(date.year, date.month, date.day);
                final isCompleted =
                    stats.dailyCompletionMap[normalizedDate] == true;
                if (isCompleted) {
                  return Positioned(
                    bottom: 1,
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppTheme.accentColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                  );
                }
                return null;
              },
            ),
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
              _showDayReadingDetail(context, selectedDay, startDate);
            },
            onPageChanged: (focusedDay) {
              _focusedDay = focusedDay;
            },
          ),

          // 범례
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildLegendItem(AppTheme.accentColor, '완료'),
                const SizedBox(width: 24),
                _buildLegendItem(
                    AppTheme.primaryColor.withOpacity(0.3), '오늘'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  void _showDayReadingDetail(
      BuildContext context, DateTime selectedDay, DateTime startDate) {
    final daysPassed = DateTime(
            selectedDay.year, selectedDay.month, selectedDay.day)
        .difference(
            DateTime(startDate.year, startDate.month, startDate.day))
        .inDays;
    final planDay = daysPassed + 1;

    if (planDay < 1) return;

    final dayReading = ref.read(dayReadingProvider(planDay));
    final settings = ref.read(settingsProvider);
    final normalizedDate = DateTime(
        selectedDay.year, selectedDay.month, selectedDay.day);

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Consumer(
        builder: (context, ref, _) {
          final isCompleted = ref
              .watch(readingRecordsProvider)
              .any((r) =>
                  r.date.year == normalizedDate.year &&
                  r.date.month == normalizedDate.month &&
                  r.date.day == normalizedDate.day &&
                  r.completed);

          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 날짜 헤더
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  '${selectedDay.year}년 ${selectedDay.month}월 ${selectedDay.day}일 (Day $planDay)',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 16),

                // 읽기 본문
                dayReading.when(
                  data: (reading) => Column(
                    children: [
                      ...reading.passages.map((passage) => ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.menu_book_rounded,
                                color: AppTheme.primaryColor),
                            title: Text(passage.displayText),
                            trailing: const Icon(Icons.open_in_new, size: 18),
                            onTap: () {
                              BibleLinkService.openPassage(
                                passage,
                                source: settings.bibleSource,
                                translation: settings.bibleTranslation,
                              );
                            },
                          )),
                    ],
                  ),
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Text('오류: $e'),
                ),

                const SizedBox(height: 16),

                // 완료 체크
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      ref
                          .read(readingRecordsProvider.notifier)
                          .toggleCompletion(normalizedDate, planDay);
                    },
                    icon: Icon(
                      isCompleted
                          ? Icons.check_circle
                          : Icons.check_circle_outline,
                    ),
                    label: Text(isCompleted ? '완료됨' : '읽기 완료'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isCompleted
                          ? AppTheme.accentColor
                          : AppTheme.primaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          );
        },
      ),
    );
  }
}
