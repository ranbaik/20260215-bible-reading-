import 'package:flutter/material.dart';
import '../../../core/theme.dart';
import '../../../providers/stats_provider.dart';

/// 주간 진도 체크 그리드
class WeeklyGrid extends StatelessWidget {
  final WeeklyData weeklyData;

  const WeeklyGrid({super.key, required this.weeklyData});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '이번 주',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: weeklyData.days.map((day) {
                final isToday = _isToday(day.date);
                return Column(
                  children: [
                    Text(
                      day.dayName,
                      style: TextStyle(
                        fontSize: 12,
                        color: isToday ? AppTheme.primaryColor : Colors.grey,
                        fontWeight:
                            isToday ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: day.completed
                            ? AppTheme.accentColor
                            : Colors.grey.withOpacity(0.15),
                        shape: BoxShape.circle,
                        border: isToday
                            ? Border.all(
                                color: AppTheme.primaryColor, width: 2)
                            : null,
                      ),
                      child: day.completed
                          ? const Icon(Icons.check,
                              color: Colors.white, size: 20)
                          : null,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${day.date.day}',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }
}
