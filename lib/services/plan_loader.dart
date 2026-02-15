import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/reading_plan.dart';

/// 플랜 JSON 파일 로드 및 검증
class PlanLoader {
  /// assets에서 플랜 로드
  static Future<ReadingPlan> loadPlan(String planId) async {
    final jsonString =
        await rootBundle.loadString('assets/plans/$planId.json');
    final json = jsonDecode(jsonString) as Map<String, dynamic>;

    if (!validate(json)) {
      throw FormatException('플랜 데이터가 올바르지 않습니다: $planId');
    }

    return ReadingPlan.fromJson(json);
  }

  /// 사용 가능한 플랜 목록 반환
  static Future<List<ReadingPlan>> loadAllPlans() async {
    final planIds = ['one_year_plan'];
    final plans = <ReadingPlan>[];

    for (final id in planIds) {
      try {
        final plan = await loadPlan(id);
        plans.add(plan);
      } catch (e) {
        // 로드 실패한 플랜은 건너뛰기
        continue;
      }
    }

    return plans;
  }

  /// JSON 데이터 검증
  static bool validate(Map<String, dynamic> json) {
    // 필수 필드 확인
    if (!json.containsKey('id') ||
        !json.containsKey('name') ||
        !json.containsKey('totalDays') ||
        !json.containsKey('readings')) {
      return false;
    }

    final totalDays = json['totalDays'] as int;
    final readings = json['readings'] as List<dynamic>;

    // 총 일수와 readings 길이 일치 확인
    if (totalDays != readings.length) {
      return false;
    }

    // 각 reading 검증
    final daySet = <int>{};
    for (final reading in readings) {
      final r = reading as Map<String, dynamic>;
      if (!r.containsKey('day') || !r.containsKey('passages')) {
        return false;
      }

      final day = r['day'] as int;
      if (day < 1 || day > totalDays) return false;
      if (daySet.contains(day)) return false; // 중복 일자
      daySet.add(day);

      final passages = r['passages'] as List<dynamic>;
      if (passages.isEmpty) return false;

      for (final passage in passages) {
        final p = passage as Map<String, dynamic>;
        if (!p.containsKey('book') || !p.containsKey('chapter')) {
          return false;
        }
      }
    }

    return true;
  }
}
