import 'package:hive_flutter/hive_flutter.dart';
import '../core/constants.dart';
import '../models/reading_record.dart';

/// Hive 초기화 및 관리 서비스
class HiveService {
  static late Box<ReadingRecord> _recordsBox;

  static Box<ReadingRecord> get recordsBox => _recordsBox;

  /// Hive 초기화 (앱 시작 시 호출)
  static Future<void> init() async {
    await Hive.initFlutter();

    // 어댑터 등록
    if (!Hive.isAdapterRegistered(AppConstants.readingRecordTypeId)) {
      Hive.registerAdapter(ReadingRecordAdapter());
    }

    // Box 열기
    _recordsBox = await Hive.openBox<ReadingRecord>(AppConstants.recordsBox);
  }

  /// 읽기 기록 저장/업데이트
  static Future<void> saveRecord(ReadingRecord record) async {
    await _recordsBox.put(record.dateKey, record);
  }

  /// 특정 날짜 기록 조회
  static ReadingRecord? getRecord(DateTime date) {
    final key =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    return _recordsBox.get(key);
  }

  /// 전체 기록 목록
  static List<ReadingRecord> getAllRecords() {
    return _recordsBox.values.toList();
  }

  /// 특정 기간 기록 조회
  static List<ReadingRecord> getRecordsInRange(DateTime start, DateTime end) {
    return _recordsBox.values.where((record) {
      return !record.date.isBefore(start) && !record.date.isAfter(end);
    }).toList();
  }

  /// 기록 삭제 (특정 날짜)
  static Future<void> deleteRecord(DateTime date) async {
    final key =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    await _recordsBox.delete(key);
  }

  /// 모든 기록 초기화
  static Future<void> clearAllRecords() async {
    await _recordsBox.clear();
  }

  /// Hive 종료
  static Future<void> close() async {
    await Hive.close();
  }
}
