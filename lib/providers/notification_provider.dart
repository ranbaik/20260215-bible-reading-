import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/reading_plan.dart';
import '../services/notification_service.dart';
import 'reading_provider.dart';
import 'settings_provider.dart';

/// 알림 서비스 프로바이더
final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

/// 알림 스케줄링 관리
final notificationSchedulerProvider = Provider<void>((ref) {
  final settings = ref.watch(settingsProvider);
  final todayReading = ref.watch(todayReadingProvider);
  final service = ref.read(notificationServiceProvider);

  if (!settings.notificationEnabled) {
    service.cancelAllNotifications();
    return;
  }

  todayReading.whenData((reading) {
    service.scheduleDailyNotification(
      time: settings.notificationTime,
      reading: reading,
    );
  });
});

/// 알림 설정 헬퍼
class NotificationHelper {
  final Ref _ref;

  NotificationHelper(this._ref);

  /// 알림 권한 요청 및 활성화
  Future<bool> enableNotifications() async {
    final service = _ref.read(notificationServiceProvider);
    await service.init();
    final granted = await service.requestPermission();

    if (granted) {
      await _ref
          .read(settingsProvider.notifier)
          .setNotificationEnabled(true);
    }

    return granted;
  }

  /// 알림 비활성화
  Future<void> disableNotifications() async {
    final service = _ref.read(notificationServiceProvider);
    await service.cancelAllNotifications();
    await _ref
        .read(settingsProvider.notifier)
        .setNotificationEnabled(false);
  }

  /// 알림 시간 변경 및 재스케줄링
  Future<void> updateNotificationTime(TimeOfDay time) async {
    await _ref.read(settingsProvider.notifier).setNotificationTime(time);

    final todayReading = _ref.read(todayReadingProvider);
    final service = _ref.read(notificationServiceProvider);

    todayReading.whenData((reading) {
      service.scheduleDailyNotification(time: time, reading: reading);
    });
  }
}

/// 알림 헬퍼 프로바이더
final notificationHelperProvider = Provider<NotificationHelper>((ref) {
  return NotificationHelper(ref);
});
