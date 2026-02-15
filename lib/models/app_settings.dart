import 'package:flutter/material.dart';
import '../core/constants.dart';

/// 앱 설정 모델
class AppSettings {
  final bool onboardingCompleted;
  final DateTime? planStartDate;
  final String selectedPlanId;
  final bool notificationEnabled;
  final TimeOfDay notificationTime;
  final BibleSource bibleSource;
  final String bibleTranslation;

  const AppSettings({
    this.onboardingCompleted = false,
    this.planStartDate,
    this.selectedPlanId = AppConstants.defaultPlanId,
    this.notificationEnabled = true,
    this.notificationTime = AppConstants.defaultNotificationTime,
    this.bibleSource = BibleSource.youversion,
    this.bibleTranslation = AppConstants.defaultTranslation,
  });

  AppSettings copyWith({
    bool? onboardingCompleted,
    DateTime? planStartDate,
    String? selectedPlanId,
    bool? notificationEnabled,
    TimeOfDay? notificationTime,
    BibleSource? bibleSource,
    String? bibleTranslation,
  }) {
    return AppSettings(
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      planStartDate: planStartDate ?? this.planStartDate,
      selectedPlanId: selectedPlanId ?? this.selectedPlanId,
      notificationEnabled: notificationEnabled ?? this.notificationEnabled,
      notificationTime: notificationTime ?? this.notificationTime,
      bibleSource: bibleSource ?? this.bibleSource,
      bibleTranslation: bibleTranslation ?? this.bibleTranslation,
    );
  }
}
