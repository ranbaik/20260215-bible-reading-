# 매일 성경 (Daily Bible Reading)

일일 성경 읽기 습관 형성을 돕는 크로스 플랫폼(iOS/Android) 모바일 앱입니다.

## 주요 기능

- **오늘의 읽기 범위 자동 표시**: 플랜 시작일 기준으로 오늘 읽을 성경 본문 자동 계산
- **외부 성경 앱 연동**: YouVersion, BibleGateway를 통한 본문 열기
- **읽기 완료 체크**: 진도율 추적 및 연속 읽기(Streak) 관리
- **통계 & 캘린더**: 주간/월간 완료율, 전체 진행률 시각화
- **매일 푸시 알림**: 지정 시간에 읽기 알림 발송
- **오프라인 우선**: 핵심 기능은 인터넷 없이 동작

## 기술 스택

- **프레임워크**: Flutter 3.19+ (Dart 3.3+)
- **상태 관리**: Riverpod 2.4+
- **로컬 DB**: Hive 2.2+ (NoSQL)
- **알림**: flutter_local_notifications 16.0+
- **차트**: fl_chart, table_calendar

## 시작하기

### 사전 준비

1. Flutter SDK 3.19+ 설치
2. Xcode (iOS 빌드용) / Android Studio 설치

### 설치 및 실행

```bash
# 의존성 설치
flutter pub get

# Hive 코드 생성 (models/*.g.dart)
flutter pub run build_runner build --delete-conflicting-outputs

# 개발 서버 실행
flutter run

# 테스트 실행
flutter test
```

### Android 빌드

```bash
flutter build apk --release
# 결과: build/app/outputs/flutter-apk/app-release.apk
```

### iOS 빌드

```bash
flutter build ios --release
# Xcode에서 Archive -> App Store Connect 업로드
```

## 프로젝트 구조

```
lib/
├── main.dart                    # 앱 진입점
├── app.dart                     # MaterialApp 및 하단 네비게이션
├── core/
│   ├── constants.dart           # 앱 상수
│   ├── theme.dart               # 라이트/다크 테마
│   └── router.dart              # 라우팅 설정
├── models/
│   ├── reading_plan.dart        # 플랜/본문 모델
│   ├── reading_record.dart      # 읽기 기록 (Hive)
│   └── app_settings.dart        # 앱 설정
├── providers/
│   ├── reading_provider.dart    # 읽기 상태 관리
│   ├── settings_provider.dart   # 설정 상태 관리
│   ├── stats_provider.dart      # 통계 계산
│   └── notification_provider.dart
├── services/
│   ├── hive_service.dart        # Hive 초기화/관리
│   ├── notification_service.dart # 푸시 알림
│   ├── plan_loader.dart         # JSON 플랜 로드
│   └── bible_link_service.dart  # 외부 링크 생성
├── screens/
│   ├── onboarding/              # 온보딩 화면
│   ├── home/                    # 홈 (오늘의 읽기)
│   ├── calendar/                # 캘린더 화면
│   ├── stats/                   # 통계 화면
│   └── settings/                # 설정 화면
└── assets/plans/
    └── one_year_plan.json       # 1년 1독 플랜 데이터
```

## 배포 체크리스트

- [ ] 앱 아이콘 교체 (`flutter_launcher_icons` 사용)
- [ ] 패키지명 변경 (com.bibleapp → 실제 도메인)
- [ ] 앱 이름 및 설명 업데이트
- [ ] 플레이스토어/앱스토어 스크린샷 준비
- [ ] 개인정보처리방침 작성

## 플랜 데이터

플랜은 JSON 파일로 관리됩니다. `assets/plans/` 디렉토리에 새 플랜을 추가할 수 있습니다.

```json
{
  "id": "plan_id",
  "name": "플랜 이름",
  "description": "설명",
  "totalDays": 365,
  "readings": [
    {
      "day": 1,
      "passages": [
        { "book": "창세기", "chapter": 1 },
        { "book": "마태복음", "chapter": 1 }
      ]
    }
  ]
}
```

## 라이선스

MIT License
