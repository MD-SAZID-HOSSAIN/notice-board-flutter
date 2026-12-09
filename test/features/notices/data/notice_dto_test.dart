import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/features/notices/data/dto/notice_dto.dart';

/// n_001 exactly as the brief gives it (Bangla shortened: not under test here).
const Map<String, Object?> _brief = <String, Object?>{
  'id': 'n_001',
  'category': 'classes',
  'title_en': 'Class rescheduled',
  'title_bn': 'শিরোনাম',
  'body_en': "Tomorrow's Math class moves from 4 PM to 5 PM.",
  'body_bn': 'বিষয়বস্তু',
  'published_at': '09:45:00',
  'is_read': false,
};

void main() {
  group('NoticeDto', () {
    test('reads the brief record (snake_case keys)', () {
      final dto = NoticeDto.fromJson(_brief);

      expect(dto.id, 'n_001');
      expect(dto.category, 'classes');
      expect(dto.titleEn, 'Class rescheduled');
      expect(dto.titleBn, 'শিরোনাম');
      expect(dto.bodyEn, "Tomorrow's Math class moves from 4 PM to 5 PM.");
      expect(dto.bodyBn, 'বিষয়বস্তু');
      expect(dto.publishedAt, '09:45:00');
      expect(dto.publishedDate, isNull, reason: 'the brief has no date');
      expect(dto.isRead, isFalse);
    });

    test('reads the optional published_date the mock adds', () {
      final dto = NoticeDto.fromJson(<String, Object?>{
        ..._brief,
        'published_date': '2026-12-08',
      });
      expect(dto.publishedDate, '2026-12-08');
    });

    test('ignores keys it does not know (a server may add fields)', () {
      final dto = NoticeDto.fromJson(<String, Object?>{..._brief, 'link': 'x'});
      expect(dto.id, 'n_001');
    });

    test('a missing required field fails', () {
      final broken = Map<String, Object?>.of(_brief)..remove('title_en');
      expect(() => NoticeDto.fromJson(broken), throwsA(anything));
    });

    test('writes snake_case keys and leaves out a null published_date', () {
      final json = NoticeDto.fromJson(_brief).toJson();
      expect(json, _brief);
      expect(json.containsKey('published_date'), isFalse);
    });
  });

  group('NoticesResponseDto', () {
    test('reads { server_time, notices }', () {
      final dto = NoticesResponseDto.fromJson(<String, Object?>{
        'server_time': '2026-12-09T20:30:00',
        'notices': <Object?>[_brief],
      });

      expect(dto.serverTime, '2026-12-09T20:30:00');
      expect(dto.notices, hasLength(1));
      expect(dto.notices.single.id, 'n_001');
    });

    test('toJson survives jsonEncode with the nested notices', () {
      final dto = NoticesResponseDto(
        serverTime: '2026-12-09T20:30:00',
        notices: <NoticeDto>[NoticeDto.fromJson(_brief)],
      );

      final decoded =
          jsonDecode(jsonEncode(dto.toJson())) as Map<String, Object?>;

      expect(decoded['server_time'], '2026-12-09T20:30:00');
      expect((decoded['notices']! as List<Object?>).single, _brief);
    });
  });

  group('MarkReadResponseDto', () {
    test('reads { id, is_read }', () {
      final dto = MarkReadResponseDto.fromJson(<String, Object?>{
        'id': 'n_003',
        'is_read': true,
      });
      expect(dto.id, 'n_003');
      expect(dto.isRead, isTrue);
      expect(dto.toJson(), <String, Object?>{'id': 'n_003', 'is_read': true});
    });
  });

  group('MarkAllReadResponseDto', () {
    test('reads { updated }', () {
      final dto = MarkAllReadResponseDto.fromJson(<String, Object?>{
        'updated': 6,
      });
      expect(dto.updated, 6);
      expect(dto.toJson(), <String, Object?>{'updated': 6});
    });
  });
}
