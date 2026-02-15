import 'package:flutter/material.dart';
import '../../../core/theme.dart';

/// 연속 읽기 배지
class StreakBadge extends StatelessWidget {
  final int streak;

  const StreakBadge({super.key, required this.streak});

  @override
  Widget build(BuildContext context) {
    if (streak <= 0) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.streakColor,
            AppTheme.streakColor.withOpacity(0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.streakColor.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            '🔥',
            style: TextStyle(fontSize: 18),
          ),
          const SizedBox(width: 6),
          Text(
            '$streak일 연속!',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

/// 주간 진도 미니 그리드
class WeeklyMiniGrid extends StatelessWidget {
  final List<bool> weekDays; // 월-일 7개

  const WeeklyMiniGrid({super.key, required this.weekDays});

  @override
  Widget build(BuildContext context) {
    const dayNames = ['월', '화', '수', '목', '금', '토', '일'];

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(7, (i) {
        final completed = i < weekDays.length ? weekDays[i] : false;
        final isToday = i == (DateTime.now().weekday - 1);

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            children: [
              Text(
                dayNames[i],
                style: TextStyle(
                  fontSize: 10,
                  color: isToday
                      ? AppTheme.primaryColor
                      : Colors.grey,
                  fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: completed
                      ? AppTheme.accentColor
                      : Colors.grey.withOpacity(0.2),
                  shape: BoxShape.circle,
                  border: isToday
                      ? Border.all(color: AppTheme.primaryColor, width: 2)
                      : null,
                ),
                child: completed
                    ? const Icon(Icons.check, color: Colors.white, size: 16)
                    : null,
              ),
            ],
          ),
        );
      }),
    );
  }
}
