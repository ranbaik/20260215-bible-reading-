import 'package:url_launcher/url_launcher.dart';
import '../core/constants.dart';
import '../models/reading_plan.dart';

/// 외부 성경 앱/웹 링크 서비스
class BibleLinkService {
  /// 성경 본문 URL 생성
  static String getUrl(
    BiblePassage passage, {
    BibleSource source = BibleSource.youversion,
    String translation = 'KRV',
  }) {
    switch (source) {
      case BibleSource.youversion:
        return _getYouVersionUrl(passage, translation);
      case BibleSource.biblegateway:
        return _getBibleGatewayUrl(passage, translation);
    }
  }

  /// YouVersion URL 생성
  static String _getYouVersionUrl(BiblePassage passage, String translation) {
    final bookCode = BibleBookCodes.youversionCodes[passage.book] ?? 'GEN';
    // YouVersion KRV version ID: 1588
    const versionId = 1588;
    final verse = passage.verseStart != null ? '.${passage.verseStart}' : '';
    return 'https://www.bible.com/bible/$versionId/$bookCode.${passage.chapter}$verse';
  }

  /// BibleGateway URL 생성
  static String _getBibleGatewayUrl(BiblePassage passage, String translation) {
    var search = '${passage.book} ${passage.chapter}';
    if (passage.verseStart != null) {
      search += ':${passage.verseStart}';
      if (passage.verseEnd != null) {
        search += '-${passage.verseEnd}';
      }
    }
    return 'https://www.biblegateway.com/passage/?search=${Uri.encodeComponent(search)}&version=$translation';
  }

  /// URL 열기
  static Future<bool> openPassage(
    BiblePassage passage, {
    BibleSource source = BibleSource.youversion,
    String translation = 'KRV',
  }) async {
    final url = getUrl(passage, source: source, translation: translation);
    final uri = Uri.parse(url);

    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        return true;
      }
    } catch (_) {
      // 실패 시 아래에서 false 반환
    }

    // YouVersion 실패 시 BibleGateway로 폴백
    if (source == BibleSource.youversion) {
      return openPassage(
        passage,
        source: BibleSource.biblegateway,
        translation: translation,
      );
    }

    return false;
  }
}
