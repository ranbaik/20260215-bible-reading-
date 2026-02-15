import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/constants.dart';
import '../../../core/theme.dart';
import '../../../models/reading_plan.dart';
import '../../../services/bible_link_service.dart';

/// 색상 팔레트 (카드별 다른 색상)
const _cardColors = [
  Color(0xFF2D5BFF), // 블루
  Color(0xFF00C853), // 그린
  Color(0xFFFF6D00), // 오렌지
  Color(0xFF9C27B0), // 퍼플
  Color(0xFFE91E63), // 핑크
];

/// 아이콘 팔레트
const _cardIcons = [
  Icons.auto_stories_rounded,
  Icons.menu_book_rounded,
  Icons.bookmark_rounded,
  Icons.library_books_rounded,
  Icons.chrome_reader_mode_rounded,
];

/// 개별 성경 본문 카드 - 프리미엄 디자인
class DailyReadingCard extends StatelessWidget {
  final BiblePassage passage;
  final BibleSource bibleSource;
  final String translation;
  final int index;

  const DailyReadingCard({
    super.key,
    required this.passage,
    required this.bibleSource,
    required this.translation,
    this.index = 0,
  });

  Future<void> _openPassage(BuildContext context) async {
    final success = await BibleLinkService.openPassage(
      passage,
      source: bibleSource,
      translation: translation,
    );

    if (!success && context.mounted) {
      final url = BibleLinkService.getUrl(
        passage,
        source: bibleSource,
        translation: translation,
      );
      await Clipboard.setData(ClipboardData(text: url));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('URL이 클립보드에 복사되었습니다'),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _cardColors[index % _cardColors.length];
    final icon = _cardIcons[index % _cardIcons.length];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _openPassage(context),
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                // 아이콘
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        color.withValues(alpha: 0.15),
                        color.withValues(alpha: 0.05),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, color: color, size: 26),
                ),
                const SizedBox(width: 16),

                // 텍스트
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        passage.book,
                        style: TextStyle(
                          color: color,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        passage.displayText,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ],
                  ),
                ),

                // 화살표
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: color,
                    size: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
