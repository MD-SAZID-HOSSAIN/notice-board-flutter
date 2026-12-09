import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/features/notices/domain/notice.dart';

void main() {
  const text = LocalizedText(en: 'Holiday notice', bn: 'ছুটির বিজ্ঞপ্তি');

  group('LocalizedText.forLanguage', () {
    test('returns English for en', () {
      expect(text.forLanguage('en'), 'Holiday notice');
    });

    test('returns Bangla for bn', () {
      expect(text.forLanguage('bn'), 'ছুটির বিজ্ঞপ্তি');
    });

    test('falls back to English for a language it does not have', () {
      expect(text.forLanguage('fr'), 'Holiday notice');
    });

    test('falls back to English when the Bangla text is blank', () {
      const blank = LocalizedText(en: 'Holiday notice', bn: '   ');
      expect(blank.forLanguage('bn'), 'Holiday notice');
    });
  });

  group('Notice', () {
    test('copyWith changes only what it is given', () {
      final notice = Notice(
        id: 'n_001',
        category: NoticeCategory.classes,
        title: text,
        body: text,
        publishedAt: DateTime(2026, 12, 9, 9, 45),
        isRead: false,
      );

      final read = notice.copyWith(isRead: true);

      expect(read.isRead, isTrue);
      expect(read.id, 'n_001');
      expect(read.publishedAt, notice.publishedAt);
      expect(notice.isRead, isFalse, reason: 'the original is not mutated');
    });
  });
}
