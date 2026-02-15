/// 성경 본문 정보
class BiblePassage {
  final String book;
  final int chapter;
  final int? verseStart;
  final int? verseEnd;

  const BiblePassage({
    required this.book,
    required this.chapter,
    this.verseStart,
    this.verseEnd,
  });

  factory BiblePassage.fromJson(Map<String, dynamic> json) {
    return BiblePassage(
      book: json['book'] as String,
      chapter: json['chapter'] as int,
      verseStart: json['verseStart'] as int?,
      verseEnd: json['verseEnd'] as int?,
    );
  }

  Map<String, dynamic> toJson() => {
        'book': book,
        'chapter': chapter,
        if (verseStart != null) 'verseStart': verseStart,
        if (verseEnd != null) 'verseEnd': verseEnd,
      };

  /// 표시 문자열 (예: "창세기 1장", "마태복음 1:1-17")
  String get displayText {
    final buffer = StringBuffer('$book $chapter장');
    if (verseStart != null) {
      buffer.write(':$verseStart');
      if (verseEnd != null && verseEnd != verseStart) {
        buffer.write('-$verseEnd');
      }
    }
    return buffer.toString();
  }
}

/// 하루치 읽기 분량
class DailyReading {
  final int day;
  final List<BiblePassage> passages;

  const DailyReading({
    required this.day,
    required this.passages,
  });

  factory DailyReading.fromJson(Map<String, dynamic> json) {
    return DailyReading(
      day: json['day'] as int,
      passages: (json['passages'] as List<dynamic>)
          .map((p) => BiblePassage.fromJson(p as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'day': day,
        'passages': passages.map((p) => p.toJson()).toList(),
      };

  /// 전체 읽기 범위 요약 (예: "창세기 1장, 시편 1장")
  String get summary => passages.map((p) => p.displayText).join(', ');
}

/// 읽기 플랜 전체
class ReadingPlan {
  final String id;
  final String name;
  final String description;
  final int totalDays;
  final List<DailyReading> readings;

  const ReadingPlan({
    required this.id,
    required this.name,
    required this.description,
    required this.totalDays,
    required this.readings,
  });

  factory ReadingPlan.fromJson(Map<String, dynamic> json) {
    return ReadingPlan(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      totalDays: json['totalDays'] as int,
      readings: (json['readings'] as List<dynamic>)
          .map((r) => DailyReading.fromJson(r as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'totalDays': totalDays,
        'readings': readings.map((r) => r.toJson()).toList(),
      };

  /// 특정 day의 읽기 분량 반환 (1-based index)
  DailyReading getReadingForDay(int day) {
    final clampedDay = ((day - 1) % totalDays) + 1;
    return readings.firstWhere(
      (r) => r.day == clampedDay,
      orElse: () => readings[(clampedDay - 1).clamp(0, readings.length - 1)],
    );
  }
}
