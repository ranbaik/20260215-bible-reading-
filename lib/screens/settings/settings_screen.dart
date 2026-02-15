import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants.dart';
import '../../core/theme.dart';
import '../../providers/notification_provider.dart';
import '../../providers/settings_provider.dart';
import '../../services/notification_service.dart';

/// 설정 화면
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('설정'),
      ),
      body: ListView(
        children: [
          // 알림 섹션
          _buildSectionHeader(context, '알림'),
          SwitchListTile(
            title: const Text('일일 읽기 알림'),
            subtitle: const Text('매일 지정 시간에 알림을 보냅니다'),
            value: settings.notificationEnabled,
            activeColor: AppTheme.primaryColor,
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
          ListTile(
            title: const Text('알림 시간'),
            subtitle: Text(_formatTime(settings.notificationTime)),
            trailing: const Icon(Icons.chevron_right),
            enabled: settings.notificationEnabled,
            onTap: settings.notificationEnabled
                ? () async {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: settings.notificationTime,
                    );
                    if (time != null) {
                      await ref
                          .read(notificationHelperProvider)
                          .updateNotificationTime(time);
                    }
                  }
                : null,
          ),
          const Divider(),

          // 성경 출처 섹션
          _buildSectionHeader(context, '성경 보기'),
          ListTile(
            title: const Text('기본 성경 출처'),
            subtitle: Text(settings.bibleSource.displayName),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showBibleSourceDialog(context, ref, settings.bibleSource),
          ),
          ListTile(
            title: const Text('번역본'),
            subtitle: Text(
              BibleTranslation.translations[settings.bibleTranslation] ??
                  settings.bibleTranslation,
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showTranslationDialog(
                context, ref, settings.bibleTranslation),
          ),
          const Divider(),

          // 플랜 섹션
          _buildSectionHeader(context, '플랜'),
          ListTile(
            title: const Text('현재 플랜'),
            subtitle: Text(_getPlanName(settings.selectedPlanId)),
            trailing: const Icon(Icons.chevron_right),
          ),
          if (settings.planStartDate != null)
            ListTile(
              title: const Text('시작일'),
              subtitle: Text(
                '${settings.planStartDate!.year}년 '
                '${settings.planStartDate!.month}월 '
                '${settings.planStartDate!.day}일',
              ),
            ),
          ListTile(
            title: const Text('플랜 초기화'),
            subtitle: const Text('진행 상황을 초기화하고 새로 시작합니다'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showResetDialog(context, ref),
          ),
          const Divider(),

          // 앱 정보
          _buildSectionHeader(context, '앱 정보'),
          const ListTile(
            title: Text('버전'),
            subtitle: Text(AppConstants.appVersion),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: AppTheme.primaryColor,
              fontWeight: FontWeight.w600,
            ),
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
        title: const Text('성경 출처 선택'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: BibleSource.values.map((source) {
            return RadioListTile<BibleSource>(
              title: Text(source.displayName),
              subtitle: Text(source.domain),
              value: source,
              groupValue: current,
              activeColor: AppTheme.primaryColor,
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
        title: const Text('번역본 선택'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: BibleTranslation.translations.entries.map((entry) {
            return RadioListTile<String>(
              title: Text(entry.value),
              subtitle: Text(entry.key),
              value: entry.key,
              groupValue: current,
              activeColor: AppTheme.primaryColor,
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
        title: const Text('플랜 초기화'),
        content: const Text('모든 읽기 기록이 삭제되고 새로운 플랜을 시작합니다.\n정말 초기화하시겠습니까?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () {
              ref.read(settingsProvider.notifier).resetPlan();
              Navigator.pop(context);
              Navigator.of(context)
                  .pushNamedAndRemoveUntil('/onboarding', (route) => false);
            },
            style: TextButton.styleFrom(foregroundColor: AppTheme.errorColor),
            child: const Text('초기화'),
          ),
        ],
      ),
    );
  }
}
