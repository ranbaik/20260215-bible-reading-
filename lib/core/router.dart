import 'package:flutter/material.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/calendar/calendar_screen.dart';
import '../screens/stats/stats_screen.dart';
import '../screens/settings/settings_screen.dart';

/// 라우트 이름 상수
class AppRoutes {
  AppRoutes._();

  static const String onboarding = '/onboarding';
  static const String home = '/';
  static const String calendar = '/calendar';
  static const String stats = '/stats';
  static const String settings = '/settings';
}

/// 라우트 생성
Route<dynamic> generateRoute(RouteSettings routeSettings) {
  switch (routeSettings.name) {
    case AppRoutes.onboarding:
      return MaterialPageRoute(builder: (_) => const OnboardingScreen());
    case AppRoutes.home:
      return MaterialPageRoute(builder: (_) => const HomeScreen());
    case AppRoutes.calendar:
      return MaterialPageRoute(builder: (_) => const CalendarScreen());
    case AppRoutes.stats:
      return MaterialPageRoute(builder: (_) => const StatsScreen());
    case AppRoutes.settings:
      return MaterialPageRoute(builder: (_) => const SettingsScreen());
    default:
      return MaterialPageRoute(
        builder: (_) => Scaffold(
          body: Center(child: Text('경로를 찾을 수 없습니다: ${routeSettings.name}')),
        ),
      );
  }
}
