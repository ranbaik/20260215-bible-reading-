import 'package:flutter/material.dart';
import '../../../core/theme.dart';

/// 연속 읽기 배지 - Premium Design
class StreakBadge extends StatelessWidget {
  final int streak;

  const StreakBadge({super.key, required this.streak});

  @override
  Widget build(BuildContext context) {
    if (streak <= 0) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: const BoxDecoration(
              gradient: AppTheme.streakGradient,
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Text(
                '🔥',
                style: TextStyle(fontSize: 13),
              ),
            ),
          ),
          const SizedBox(width: 7),
          Text(
            '$streak일',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 14,
              letterSpacing: -0.3,
            ),
          ),
        ],
      ),
    );
  }
}

/// 주간 진도 미니 그리드 - Premium Design
class WeeklyMiniGrid extends StatelessWidget {
  final List<bool> weekDays; // 월-일 7개

  const WeeklyMiniGrid({super.key, required this.weekDays});

  @override
  Widget build(BuildContext context) {
    const dayNames = ['월', '화', '수', '목', '금', '토', '일'];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: List.generate(7, (i) {
        final completed = i < weekDays.length ? weekDays[i] : false;
        final isToday = i == (DateTime.now().weekday - 1);

        return Column(
          children: [
            Text(
              dayNames[i],
              style: TextStyle(
                fontSize: 11,
                color: isToday
                    ? AppTheme.primaryColor
                    : Colors.grey.shade500,
                fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(height: 8),
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                gradient: completed ? AppTheme.successGradient : null,
                color: completed ? null : Colors.grey.shade100,
                shape: BoxShape.circle,
                border: isToday && !completed
                    ? Border.all(color: AppTheme.primaryColor, width: 2.5)
                    : null,
                boxShadow: completed
                    ? [
                        BoxShadow(
                          color: AppTheme.accentColor.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: completed
                  ? const Icon(Icons.check_rounded, color: Colors.white, size: 18)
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
          ],
        );
      }),
    );
  }
}
