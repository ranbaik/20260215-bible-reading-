import 'package:flutter/material.dart';

/// 앱 전체에서 사용하는 상수 정의
class AppConstants {
  AppConstants._();

  // 앱 정보
  static const String appName = '매일 성경';
  static const String appVersion = '1.0.0';

  // 기본값
  static const TimeOfDay defaultNotificationTime = TimeOfDay(hour: 7, minute: 0);
  static const String defaultPlanId = 'one_year_plan';
  static const String defaultTranslation = 'KRV';

  // Hive Box 이름
  static const String settingsBox = 'settings_box';
  static const String recordsBox = 'records_box';
  static const String plansBox = 'plans_box';

  // Hive Type IDs
  static const int readingRecordTypeId = 0;
  static const int appSettingsTypeId = 1;

  // SharedPreferences 키
  static const String keyOnboardingCompleted = 'onboarding_completed';
  static const String keyPlanStartDate = 'plan_start_date';
  static const String keySelectedPlanId = 'selected_plan_id';
  static const String keyNotificationEnabled = 'notification_enabled';
  static const String keyNotificationHour = 'notification_hour';
  static const String keyNotificationMinute = 'notification_minute';
  static const String keyBibleSource = 'bible_source';
  static const String keyBibleTranslation = 'bible_translation';

  // 알림 채널
  static const String notificationChannelId = 'daily_reading';
  static const String notificationChannelName = '일일 읽기 알림';
  static const String notificationChannelDesc = '매일 성경 읽기 알림을 보냅니다';
  static const int notificationId = 100;
}

/// 성경 출처 열거형
enum BibleSource {
  youversion('YouVersion', 'bible.com'),
  biblegateway('BibleGateway', 'biblegateway.com');

  final String displayName;
  final String domain;
  const BibleSource(this.displayName, this.domain);
}

/// 성경 번역본
class BibleTranslation {
  static const Map<String, String> translations = {
    'KRV': '개역개정',
    'NIV': 'NIV (English)',
    'ESV': 'ESV (English)',
    'NKRV': '개역한글',
    'KLB': '현대인의 성경',
  };
}

/// 성경 책 이름 → YouVersion 코드 매핑
class BibleBookCodes {
  static const Map<String, String> youversionCodes = {
    '창세기': 'GEN',
    '출애굽기': 'EXO',
    '레위기': 'LEV',
    '민수기': 'NUM',
    '신명기': 'DEU',
    '여호수아': 'JOS',
    '사사기': 'JDG',
    '룻기': 'RUT',
    '사무엘상': '1SA',
    '사무엘하': '2SA',
    '열왕기상': '1KI',
    '열왕기하': '2KI',
    '역대상': '1CH',
    '역대하': '2CH',
    '에스라': 'EZR',
    '느헤미야': 'NEH',
    '에스더': 'EST',
    '욥기': 'JOB',
    '시편': 'PSA',
    '잠언': 'PRO',
    '전도서': 'ECC',
    '아가': 'SNG',
    '이사야': 'ISA',
    '예레미야': 'JER',
    '예레미야애가': 'LAM',
    '에스겔': 'EZK',
    '다니엘': 'DAN',
    '호세아': 'HOS',
    '요엘': 'JOL',
    '아모스': 'AMO',
    '오바댜': 'OBA',
    '요나': 'JON',
    '미가': 'MIC',
    '나훔': 'NAM',
    '하박국': 'HAB',
    '스바냐': 'ZEP',
    '학개': 'HAG',
    '스가랴': 'ZEC',
    '말라기': 'MAL',
    '마태복음': 'MAT',
    '마가복음': 'MRK',
    '누가복음': 'LUK',
    '요한복음': 'JHN',
    '사도행전': 'ACT',
    '로마서': 'ROM',
    '고린도전서': '1CO',
    '고린도후서': '2CO',
    '갈라디아서': 'GAL',
    '에베소서': 'EPH',
    '빌립보서': 'PHP',
    '골로새서': 'COL',
    '데살로니가전서': '1TH',
    '데살로니가후서': '2TH',
    '디모데전서': '1TI',
    '디모데후서': '2TI',
    '디도서': 'TIT',
    '빌레몬서': 'PHM',
    '히브리서': 'HEB',
    '야고보서': 'JAS',
    '베드로전서': '1PE',
    '베드로후서': '2PE',
    '요한1서': '1JN',
    '요한2서': '2JN',
    '요한3서': '3JN',
    '유다서': 'JUD',
    '요한계시록': 'REV',
  };
}
