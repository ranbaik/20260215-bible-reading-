import 'package:hive/hive.dart';

part 'reading_record.g.dart';

/// 읽기 완료 기록
@HiveType(typeId: 0)
class ReadingRecord extends HiveObject {
  @HiveField(0)
  final DateTime date;

  @HiveField(1)
  final int planDay;

  @HiveField(2)
  final bool completed;

  @HiveField(3)
  final DateTime? completedAt;

  ReadingRecord({
    required this.date,
    required this.planDay,
    required this.completed,
    this.completedAt,
  });

  /// date를 키로 사용하기 위한 문자열 변환 (yyyy-MM-dd)
  String get dateKey =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  /// 완료 상태 토글한 새 레코드
  ReadingRecord copyWith({
    DateTime? date,
    int? planDay,
    bool? completed,
    DateTime? completedAt,
  }) {
    return ReadingRecord(
      date: date ?? this.date,
      planDay: planDay ?? this.planDay,
      completed: completed ?? this.completed,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}
