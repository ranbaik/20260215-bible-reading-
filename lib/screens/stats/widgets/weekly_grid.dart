import 'package:flutter/material.dart';
import '../../../core/theme.dart';
import '../../../providers/stats_provider.dart';

/// 주간 진도 체크 그리드 - Premium Design
class WeeklyGrid extends StatelessWidget {
  final WeeklyData weeklyData;

  const WeeklyGrid({super.key, required this.weeklyData});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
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
          Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  color: AppTheme.accentColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '이번 주',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                    ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.accentColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${weeklyData.days.where((d) => d.completed).length}/7',
                  style: const TextStyle(
                    color: AppTheme.accentColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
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
                      color: isToday
                          ? AppTheme.primaryColor
                          : Colors.grey.shade500,
                      fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 10),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      gradient: day.completed ? AppTheme.successGradient : null,
                      color: day.completed ? null : Colors.grey.shade100,
                      shape: BoxShape.circle,
                      border: isToday && !day.completed
                          ? Border.all(
                              color: AppTheme.primaryColor, width: 2.5)
                          : null,
                      boxShadow: day.completed
                          ? [
                              BoxShadow(
                                color:
                                    AppTheme.accentColor.withValues(alpha: 0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: day.completed
                        ? const Icon(Icons.check_rounded,
                            color: Colors.white, size: 20)
                        : isToday
                            ? Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: AppTheme.primaryColor,
                                  shape: BoxShape.circle,
                                ),
                              )
                            : null,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${day.date.day}',
                    style: TextStyle(
                      fontSize: 11,
                      color: isToday
                          ? AppTheme.primaryColor
                          : Colors.grey.shade500,
                      fontWeight: isToday ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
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
