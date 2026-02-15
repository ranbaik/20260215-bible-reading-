import 'package:flutter_test/flutter_test.dart';
import 'package:daily_bible_reading/services/plan_loader.dart';
import 'package:daily_bible_reading/models/reading_plan.dart';

void main() {
  group('PlanValidator', () {
    test('유효한 플랜 JSON 검증 통과', () {
      final validJson = {
        'id': 'test_plan',
        'name': '테스트 플랜',
        'description': '테스트용 플랜',
        'totalDays': 3,
        'readings': [
          {
            'day': 1,
            'passages': [
              {'book': '창세기', 'chapter': 1}
            ]
          },
          {
            'day': 2,
            'passages': [
              {'book': '창세기', 'chapter': 2}
            ]
          },
          {
            'day': 3,
            'passages': [
              {'book': '창세기', 'chapter': 3}
            ]
          },
        ],
      };

      expect(PlanLoader.validate(validJson), isTrue);
    });

    test('totalDays와 readings 길이 불일치 시 실패', () {
      final invalidJson = {
        'id': 'test',
        'name': 'test',
        'description': 'test',
        'totalDays': 5,
        'readings': [
          {
            'day': 1,
            'passages': [
              {'book': '창세기', 'chapter': 1}
            ]
          },
        ],
      };

      expect(PlanLoader.validate(invalidJson), isFalse);
    });

    test('필수 필드 누락 시 실패', () {
      final missingFields = {
        'id': 'test',
        'totalDays': 1,
      };

      expect(PlanLoader.validate(missingFields), isFalse);
    });

    test('중복 day 번호 시 실패', () {
      final duplicateDay = {
        'id': 'test',
        'name': 'test',
        'description': 'test',
        'totalDays': 2,
        'readings': [
          {
            'day': 1,
            'passages': [
              {'book': '창세기', 'chapter': 1}
            ]
          },
          {
            'day': 1,
            'passages': [
              {'book': '창세기', 'chapter': 2}
            ]
          },
        ],
      };

      expect(PlanLoader.validate(duplicateDay), isFalse);
    });

    test('빈 passages 시 실패', () {
      final emptyPassages = {
        'id': 'test',
        'name': 'test',
        'description': 'test',
        'totalDays': 1,
        'readings': [
          {'day': 1, 'passages': []},
        ],
      };

      expect(PlanLoader.validate(emptyPassages), isFalse);
    });
  });

  group('ReadingPlan 모델', () {
    test('JSON 파싱', () {
      final json = {
        'id': 'test_plan',
        'name': '테스트 플랜',
        'description': '테스트',
        'totalDays': 2,
        'readings': [
          {
            'day': 1,
            'passages': [
              {'book': '창세기', 'chapter': 1},
              {'book': '시편', 'chapter': 1},
            ]
          },
          {
            'day': 2,
            'passages': [
              {'book': '창세기', 'chapter': 2, 'verseStart': 1, 'verseEnd': 17},
            ]
          },
        ],
      };

      final plan = ReadingPlan.fromJson(json);

      expect(plan.id, 'test_plan');
      expect(plan.totalDays, 2);
      expect(plan.readings.length, 2);
      expect(plan.readings[0].passages.length, 2);
      expect(plan.readings[0].passages[0].book, '창세기');
      expect(plan.readings[1].passages[0].verseStart, 1);
      expect(plan.readings[1].passages[0].verseEnd, 17);
    });

    test('getReadingForDay 정상 동작', () {
      final plan = ReadingPlan(
        id: 'test',
        name: 'test',
        description: 'test',
        totalDays: 3,
        readings: [
          const DailyReading(day: 1, passages: [
            BiblePassage(book: '창세기', chapter: 1),
          ]),
          const DailyReading(day: 2, passages: [
            BiblePassage(book: '창세기', chapter: 2),
          ]),
          const DailyReading(day: 3, passages: [
            BiblePassage(book: '창세기', chapter: 3),
          ]),
        ],
      );

      expect(plan.getReadingForDay(1).passages[0].chapter, 1);
      expect(plan.getReadingForDay(2).passages[0].chapter, 2);
      expect(plan.getReadingForDay(3).passages[0].chapter, 3);
    });

    test('getReadingForDay 순환 동작 (day > totalDays)', () {
      final plan = ReadingPlan(
        id: 'test',
        name: 'test',
        description: 'test',
        totalDays: 3,
        readings: [
          const DailyReading(day: 1, passages: [
            BiblePassage(book: '창세기', chapter: 1),
          ]),
          const DailyReading(day: 2, passages: [
            BiblePassage(book: '창세기', chapter: 2),
          ]),
          const DailyReading(day: 3, passages: [
            BiblePassage(book: '창세기', chapter: 3),
          ]),
        ],
      );

      // Day 4 → 순환해서 Day 1
      expect(plan.getReadingForDay(4).passages[0].chapter, 1);
    });
  });

  group('BiblePassage', () {
    test('displayText - 장만 표시', () {
      const passage = BiblePassage(book: '창세기', chapter: 1);
      expect(passage.displayText, '창세기 1장');
    });

    test('displayText - 절 범위 표시', () {
      const passage = BiblePassage(
          book: '마태복음', chapter: 1, verseStart: 1, verseEnd: 17);
      expect(passage.displayText, '마태복음 1장:1-17');
    });

    test('displayText - 단일 절 표시', () {
      const passage =
          BiblePassage(book: '시편', chapter: 23, verseStart: 1, verseEnd: 1);
      expect(passage.displayText, '시편 23장:1');
    });
  });

  group('DailyReading', () {
    test('summary 표시', () {
      const reading = DailyReading(day: 1, passages: [
        BiblePassage(book: '창세기', chapter: 1),
        BiblePassage(book: '시편', chapter: 1),
        BiblePassage(book: '마태복음', chapter: 1),
      ]);

      expect(reading.summary, '창세기 1장, 시편 1장, 마태복음 1장');
    });
  });
}
