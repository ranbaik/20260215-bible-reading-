import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants.dart';
import '../models/app_settings.dart';

/// SharedPreferences 인스턴스 프로바이더
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences를 ProviderScope에서 override해야 합니다');
});

/// 앱 설정 상태 관리
class SettingsNotifier extends StateNotifier<AppSettings> {
  final SharedPreferences _prefs;

  SettingsNotifier(this._prefs) : super(_loadFromPrefs(_prefs));

  static AppSettings _loadFromPrefs(SharedPreferences prefs) {
    final startDateStr = prefs.getString(AppConstants.keyPlanStartDate);
    return AppSettings(
      onboardingCompleted:
          prefs.getBool(AppConstants.keyOnboardingCompleted) ?? false,
      planStartDate:
          startDateStr != null ? DateTime.parse(startDateStr) : null,
      selectedPlanId:
          prefs.getString(AppConstants.keySelectedPlanId) ??
          AppConstants.defaultPlanId,
      notificationEnabled:
          prefs.getBool(AppConstants.keyNotificationEnabled) ?? true,
      notificationTime: TimeOfDay(
        hour: prefs.getInt(AppConstants.keyNotificationHour) ?? 7,
        minute: prefs.getInt(AppConstants.keyNotificationMinute) ?? 0,
      ),
      bibleSource: BibleSource.values[
          prefs.getInt(AppConstants.keyBibleSource) ?? 0],
      bibleTranslation:
          prefs.getString(AppConstants.keyBibleTranslation) ??
          AppConstants.defaultTranslation,
    );
  }

  /// 온보딩 완료
  Future<void> completeOnboarding() async {
    await _prefs.setBool(AppConstants.keyOnboardingCompleted, true);
    state = state.copyWith(onboardingCompleted: true);
  }

  /// 플랜 시작
  Future<void> startPlan(String planId, DateTime startDate) async {
    await _prefs.setString(AppConstants.keySelectedPlanId, planId);
    await _prefs.setString(
        AppConstants.keyPlanStartDate, startDate.toIso8601String());
    state = state.copyWith(
      selectedPlanId: planId,
      planStartDate: startDate,
    );
  }

  /// 알림 설정 변경
  Future<void> setNotificationEnabled(bool enabled) async {
    await _prefs.setBool(AppConstants.keyNotificationEnabled, enabled);
    state = state.copyWith(notificationEnabled: enabled);
  }

  /// 알림 시간 변경
  Future<void> setNotificationTime(TimeOfDay time) async {
    await _prefs.setInt(AppConstants.keyNotificationHour, time.hour);
    await _prefs.setInt(AppConstants.keyNotificationMinute, time.minute);
    state = state.copyWith(notificationTime: time);
  }

  /// 성경 출처 변경
  Future<void> setBibleSource(BibleSource source) async {
    await _prefs.setInt(AppConstants.keyBibleSource, source.index);
    state = state.copyWith(bibleSource: source);
  }

  /// 번역본 변경
  Future<void> setBibleTranslation(String translation) async {
    await _prefs.setString(AppConstants.keyBibleTranslation, translation);
    state = state.copyWith(bibleTranslation: translation);
  }

  /// 플랜 초기화
  Future<void> resetPlan() async {
    await _prefs.remove(AppConstants.keyPlanStartDate);
    await _prefs.remove(AppConstants.keySelectedPlanId);
    state = state.copyWith(
      planStartDate: null,
      selectedPlanId: AppConstants.defaultPlanId,
    );
  }
}

/// 설정 프로바이더
final settingsProvider =
    StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return SettingsNotifier(prefs);
});
