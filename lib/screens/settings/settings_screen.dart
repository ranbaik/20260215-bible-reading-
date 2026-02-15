import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants.dart';
import '../../core/theme.dart';
import '../../providers/notification_provider.dart';
import '../../providers/settings_provider.dart';

/// 설정 화면 - Premium Design
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // 그라디언트 헤더
          SliverToBoxAdapter(
            child: _buildHeader(context),
          ),

          // 설정 항목들
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),

                  // 알림 섹션
                  _buildSectionTitle(context, '알림', Icons.notifications_rounded),
                  const SizedBox(height: 10),
                  _buildSettingsCard(
                    context,
                    children: [
                      _buildSwitchTile(
                        context,
                        icon: Icons.alarm_rounded,
                        iconColor: AppTheme.streakColor,
                        title: '일일 읽기 알림',
                        subtitle: '매일 지정 시간에 알림을 보냅니다',
                        value: settings.notificationEnabled,
                        onChanged: (enabled) async {
                          if (enabled) {
                            final granted = await ref
                                .read(notificationHelperProvider)
                                .enableNotifications();
                            if (!granted && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('알림을 받으려면 설정에서 권한을 허용하세요'),
                                ),
                              );
                            }
                          } else {
                            await ref
                                .read(notificationHelperProvider)
                                .disableNotifications();
                          }
                        },
                      ),
                      if (settings.notificationEnabled) ...[
                        Container(
                          height: 1,
                          margin: const EdgeInsets.symmetric(horizontal: 16),
                          color: Colors.grey.shade100,
                        ),
                        _buildTile(
                          context,
                          icon: Icons.schedule_rounded,
                          iconColor: AppTheme.primaryColor,
                          title: '알림 시간',
                          subtitle: _formatTime(settings.notificationTime),
                          onTap: () async {
                            final time = await showTimePicker(
                              context: context,
                              initialTime: settings.notificationTime,
                            );
                            if (time != null) {
                              await ref
                                  .read(notificationHelperProvider)
                                  .updateNotificationTime(time);
                            }
                          },
                        ),
                      ],
                    ],
                  ),

                  const SizedBox(height: 24),

                  // 성경 보기 섹션
                  _buildSectionTitle(context, '성경 보기', Icons.menu_book_rounded),
                  const SizedBox(height: 10),
                  _buildSettingsCard(
                    context,
                    children: [
                      _buildTile(
                        context,
                        icon: Icons.language_rounded,
                        iconColor: const Color(0xFF2D5BFF),
                        title: '기본 성경 출처',
                        subtitle: settings.bibleSource.displayName,
                        onTap: () => _showBibleSourceDialog(
                            context, ref, settings.bibleSource),
                      ),
                      Container(
                        height: 1,
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        color: Colors.grey.shade100,
                      ),
                      _buildTile(
                        context,
                        icon: Icons.translate_rounded,
                        iconColor: const Color(0xFF9C27B0),
                        title: '번역본',
                        subtitle: BibleTranslation
                                .translations[settings.bibleTranslation] ??
                            settings.bibleTranslation,
                        onTap: () => _showTranslationDialog(
                            context, ref, settings.bibleTranslation),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // 플랜 섹션
                  _buildSectionTitle(context, '플랜', Icons.auto_stories_rounded),
                  const SizedBox(height: 10),
                  _buildSettingsCard(
                    context,
                    children: [
                      _buildTile(
                        context,
                        icon: Icons.bookmark_rounded,
                        iconColor: AppTheme.accentColor,
                        title: '현재 플랜',
                        subtitle: _getPlanName(settings.selectedPlanId),
                      ),
                      if (settings.planStartDate != null) ...[
                        Container(
                          height: 1,
                          margin: const EdgeInsets.symmetric(horizontal: 16),
                          color: Colors.grey.shade100,
                        ),
                        _buildTile(
                          context,
                          icon: Icons.calendar_today_rounded,
                          iconColor: AppTheme.goldColor,
                          title: '시작일',
                          subtitle:
                              '${settings.planStartDate!.year}년 '
                              '${settings.planStartDate!.month}월 '
                              '${settings.planStartDate!.day}일',
                        ),
                      ],
                      Container(
                        height: 1,
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        color: Colors.grey.shade100,
                      ),
                      _buildTile(
                        context,
                        icon: Icons.refresh_rounded,
                        iconColor: AppTheme.errorColor,
                        title: '플랜 초기화',
                        subtitle: '진행 상황을 초기화하고 새로 시작합니다',
                        onTap: () => _showResetDialog(context, ref),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // 앱 정보
                  _buildSectionTitle(context, '앱 정보', Icons.info_outline_rounded),
                  const SizedBox(height: 10),
                  _buildSettingsCard(
                    context,
                    children: [
                      _buildTile(
                        context,
                        icon: Icons.smartphone_rounded,
                        iconColor: Colors.grey.shade500,
                        title: '버전',
                        subtitle: AppConstants.appVersion,
                      ),
                    ],
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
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
                '설정',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '앱을 나에게 맞게 설정하세요',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(
      BuildContext context, String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppTheme.primaryColor),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              color: AppTheme.primaryColor,
              fontWeight: FontWeight.w700,
              fontSize: 14,
              letterSpacing: -0.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsCard(BuildContext context,
      {required List<Widget> children}) {
    return Container(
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
      child: Column(children: children),
    );
  }

  Widget _buildTile(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              if (onTap != null)
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: Colors.grey.shade400,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSwitchTile(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppTheme.primaryColor,
          ),
        ],
      ),
    );
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final period = time.period == DayPeriod.am ? '오전' : '오후';
    return '$period $hour시 ${time.minute.toString().padLeft(2, '0')}분';
  }

  String _getPlanName(String planId) {
    switch (planId) {
      case 'one_year_plan':
        return '1년 1독 플랜';
      default:
        return planId;
    }
  }

  void _showBibleSourceDialog(
      BuildContext context, WidgetRef ref, BibleSource current) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          '성경 출처 선택',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: BibleSource.values.map((source) {
            return RadioListTile<BibleSource>(
              title: Text(source.displayName,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(source.domain),
              value: source,
              groupValue: current,
              activeColor: AppTheme.primaryColor,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              onChanged: (value) {
                if (value != null) {
                  ref.read(settingsProvider.notifier).setBibleSource(value);
                  Navigator.pop(context);
                }
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showTranslationDialog(
      BuildContext context, WidgetRef ref, String current) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          '번역본 선택',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: BibleTranslation.translations.entries.map((entry) {
            return RadioListTile<String>(
              title: Text(entry.value,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(entry.key),
              value: entry.key,
              groupValue: current,
              activeColor: AppTheme.primaryColor,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              onChanged: (value) {
                if (value != null) {
                  ref
                      .read(settingsProvider.notifier)
                      .setBibleTranslation(value);
                  Navigator.pop(context);
                }
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showResetDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.errorColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child:
                  const Icon(Icons.warning_rounded, color: AppTheme.errorColor, size: 20),
            ),
            const SizedBox(width: 12),
            const Text(
              '플랜 초기화',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        content: const Text(
          '모든 읽기 기록이 삭제되고 새로운 플랜을 시작합니다.\n정말 초기화하시겠습니까?',
          style: TextStyle(height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: Text('취소',
                style: TextStyle(color: Colors.grey.shade600)),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(settingsProvider.notifier).resetPlan();
              Navigator.pop(context);
              Navigator.of(context)
                  .pushNamedAndRemoveUntil('/onboarding', (route) => false);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('초기화'),
          ),
        ],
      ),
    );
  }
}
