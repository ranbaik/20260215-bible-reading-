import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app.dart';
import 'providers/settings_provider.dart';
import 'services/hive_service.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 로케일 데이터 초기화 (table_calendar 한국어 지원)
  await initializeDateFormatting('ko_KR', null);

  // Hive 초기화
  await HiveService.init();

  // SharedPreferences 초기화
  final prefs = await SharedPreferences.getInstance();

  // 알림 서비스 초기화
  final notificationService = NotificationService();
  await notificationService.init();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const MyApp(),
    ),
  );
}
