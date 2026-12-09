import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/features/notices/data/dto/notice_dto.dart';
import 'package:notice_board/features/notices/data/notice_mapper.dart';
import 'package:notice_board/features/notices/domain/notice.dart';

NoticeDto _dto({
  String category = 'exams',
  String publishedAt = '16:00:01',
  String? publishedDate = '2026-12-08',
  bool isRead = false,
}) => NoticeDto(
  id: 'n_003',
  category: category,
  titleEn: 'Exam reminder',
  titleBn: 'পরীক্ষার অনুস্মারক',
  bodyEn: 'Model Test 2 starts tomorrow at 10 AM.',
  bodyBn: 'মডেল টেস্ট ২ আগামীকাল শুরু হবে।',
  publishedAt: publishedAt,
  publishedDate: publishedDate,
  isRead: isRead,
);

void main() {
  final fallback = DateTime(2026, 12, 9);

  group('NoticeDto.toDomain', () {
    test('maps every field', () {
      final notice = _dto(isRead: true).toDomain(fallbackDate: fallback);

      expect(notice.id, 'n_003');
      expect(notice.category, NoticeCategory.exams);
      expect(notice.title.en, 'Exam reminder');
      expect(notice.title.bn, 'পরীক্ষার অনুস্মারক');
      expect(notice.body.en, 'Model Test 2 starts tomorrow at 10 AM.');
      expect(notice.body.bn, 'মডেল টেস্ট ২ আগামীকাল শুরু হবে।');
      expect(notice.publishedAt, DateTime(2026, 12, 8, 16, 0, 1));
      expect(notice.isRead, isTrue);
    });

    test('maps each known category', () {
      for (final category in NoticeCategory.values) {
        expect(
          _dto(category: category.name)
              .toDomain(fallbackDate: fallback)
              .category,
          category,
        );
      }
    });

    test('an unknown category becomes general instead of failing', () {
      expect(
        _dto(category: 'sports').toDomain(fallbackDate: fallback).category,
        NoticeCategory.general,
      );
    });

    test('without published_date it uses the fallback date', () {
      final notice = _dto(publishedDate: null).toDomain(fallbackDate: fallback);
      expect(notice.publishedAt, DateTime(2026, 12, 9, 16, 0, 1));
    });

    test('a bad published_at is a FormatException', () {
      expect(
        () => _dto(publishedAt: '4pm').toDomain(fallbackDate: fallback),
        throwsFormatException,
      );
    });

    test('a bad published_date is a FormatException', () {
      expect(
        () =>
            _dto(publishedDate: '08/12/2026').toDomain(fallbackDate: fallback),
        throwsFormatException,
      );
    });
  });

  group('NoticesResponseDto.toSnapshot', () {
    test('parses server_time and maps the notices in order', () {
      final snapshot = NoticesResponseDto(
        serverTime: '2026-12-09T20:30:00',
        notices: <NoticeDto>[_dto(), _dto(publishedDate: null)],
      ).toSnapshot();

      expect(snapshot.serverTime, DateTime(2026, 12, 9, 20, 30));
      expect(snapshot.notices, hasLength(2));
      expect(
        snapshot.notices.first.publishedAt,
        DateTime(2026, 12, 8, 16, 0, 1),
      );
      expect(
        snapshot.notices.last.publishedAt,
        DateTime(2026, 12, 9, 16, 0, 1),
        reason: 'a record with no date takes the date of server_time',
      );
    });

    test('a bad server_time is a FormatException', () {
      expect(
        () => const NoticesResponseDto(
          serverTime: 'yesterday',
          notices: <NoticeDto>[],
        ).toSnapshot(),
        throwsFormatException,
      );
    });
  });
}
