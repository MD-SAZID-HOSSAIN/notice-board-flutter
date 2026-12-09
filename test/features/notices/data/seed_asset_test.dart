import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/features/notices/data/wire_format.dart';
import 'package:notice_board/features/notices/domain/notice.dart';

const String _assetPath = 'assets/data/notices.json';

/// The 5 records as the brief gives them (English, category, time, read flag).
/// The Bangla is checked against `docs/decisions.md`, not retyped here.
const List<Map<String, Object?>> _givenEnglish = <Map<String, Object?>>[
  <String, Object?>{
    'id': 'n_001',
    'category': 'classes',
    'title_en': 'Class rescheduled',
    'body_en': "Tomorrow's Math class moves from 4 PM to 5 PM.",
    'published_at': '09:45:00',
    'is_read': false,
  },
  <String, Object?>{
    'id': 'n_002',
    'category': 'general',
    'title_en': 'Holiday notice',
    'body_en': 'Classes will be off on Monday for the national holiday.',
    'published_at': '11:59:59',
    'is_read': true,
  },
  <String, Object?>{
    'id': 'n_003',
    'category': 'exams',
    'title_en': 'Exam reminder',
    'body_en':
        'Model Test 2 starts tomorrow at 10 AM. Be ready 10 minutes early.',
    'published_at': '16:00:01',
    'is_read': false,
  },
  <String, Object?>{
    'id': 'n_004',
    'category': 'general',
    'title_en': 'App update available',
    'body_en': 'Update the app to get the latest fixes and features.',
    'published_at': '17:30:00',
    'is_read': true,
  },
  <String, Object?>{
    'id': 'n_005',
    'category': 'classes',
    'title_en': 'Live class recording available',
    'body_en': "Yesterday's English class recording is now available.",
    'published_at': '19:00:00',
    'is_read': true,
  },
];

List<Map<String, dynamic>> _loadSeed() {
  final decoded =
      jsonDecode(File(_assetPath).readAsStringSync()) as Map<String, dynamic>;
  return (decoded['notices'] as List<dynamic>).cast<Map<String, dynamic>>();
}

/// The user-supplied Bangla rows of the appendix in `docs/decisions.md`.
Map<String, ({String title, String body})> _givenBangla() {
  final rows = <String, ({String title, String body})>{};
  for (final line in File('docs/decisions.md').readAsLinesSync()) {
    if (!line.startsWith('| n_00')) continue;
    final cells = line.split('|').map((cell) => cell.trim()).toList();
    rows[cells[1]] = (title: cells[2], body: cells[3]);
  }
  return rows;
}

/// The notices n_006 to n_012 as approved in `test/fixtures/notices-n006-n012.md`,
/// in asset shape. The draft has three tables (details, English, Bangla).
Map<String, Map<String, Object?>> _approvedDraft() {
  final details = <String, Map<String, Object?>>{};
  final english = <String, List<String>>{};
  final bangla = <String, List<String>>{};
  for (final line in File(
    'test/fixtures/notices-n006-n012.md',
  ).readAsLinesSync()) {
    if (!line.startsWith('| n_0')) continue;
    final cells = line
        .substring(1, line.length - 1)
        .split('|')
        .map((cell) => cell.trim())
        .toList();
    if (cells.length == 4) {
      details[cells[0]] = <String, Object?>{
        'category': cells[1],
        'published_at': cells[2],
        'is_read': cells[3] == 'true',
      };
    } else if (!english.containsKey(cells[0])) {
      english[cells[0]] = <String>[cells[1], cells[2]];
    } else {
      bangla[cells[0]] = <String>[cells[1], cells[2]];
    }
  }
  return <String, Map<String, Object?>>{
    for (final id in details.keys)
      id: <String, Object?>{
        'id': id,
        'category': details[id]!['category'],
        'title_en': english[id]![0],
        'title_bn': bangla[id]![0],
        'body_en': english[id]![1],
        'body_bn': bangla[id]![1],
        'published_at': details[id]!['published_at'],
        'is_read': details[id]!['is_read'],
      },
  };
}

void main() {
  late List<Map<String, dynamic>> seed;

  setUpAll(() => seed = _loadSeed());

  group('the seed file', () {
    test('every record has exactly the brief fields (DA3)', () {
      const fields = <String>{
        'id',
        'category',
        'title_en',
        'title_bn',
        'body_en',
        'body_bn',
        'published_at',
        'is_read',
      };
      for (final record in seed) {
        expect(record.keys.toSet(), fields, reason: '${record['id']}');
      }
    });

    test(
      'ids are n_001, n_002, ... in file order, so positions are stable',
      () {
        expect(seed.map((r) => r['id']), <String>[
          for (var i = 1; i <= seed.length; i++)
            'n_${i.toString().padLeft(3, '0')}',
        ]);
      },
    );

    test('categories are known and published_at is HH:mm:ss', () {
      final categories = NoticeCategory.values.map((c) => c.name).toSet();
      for (final record in seed) {
        expect(
          categories,
          contains(record['category']),
          reason: '${record['id']}',
        );
        expect(
          () => parseClockTime(record['published_at'] as String),
          returnsNormally,
        );
      }
    });

    test('titles and bodies exist in English and Bangla', () {
      for (final record in seed) {
        for (final key in <String>[
          'title_en',
          'title_bn',
          'body_en',
          'body_bn',
        ]) {
          expect(
            (record[key] as String).trim(),
            isNotEmpty,
            reason: '${record['id']} $key',
          );
        }
      }
    });

    test('there is no random data: the file does not change between reads', () {
      expect(_loadSeed(), seed);
    });

    test('has 12 notices (DA1)', () {
      expect(seed, hasLength(12));
    });

    test('mixes categories and read flags, so every state can be shown', () {
      int count(bool Function(Map<String, dynamic>) test) =>
          seed.where(test).length;

      for (final category in NoticeCategory.values) {
        expect(
          count((r) => r['category'] == category.name),
          4,
          reason: '${category.name} notices (for the phase 5 chips)',
        );
      }
      expect(count((r) => r['is_read'] == false), 6, reason: 'unread at start');
      expect(count((r) => r['is_read'] == true), 6, reason: 'read at start');
    });
  });

  group('the 7 new notices are the ones you approved (D-25)', () {
    test('every field matches test/fixtures/notices-n006-n012.md', () {
      final approved = _approvedDraft();
      expect(approved.keys, <String>[
        for (var i = 6; i <= 12; i++) 'n_${i.toString().padLeft(3, '0')}',
      ]);

      for (final entry in approved.entries) {
        final record = seed.singleWhere((r) => r['id'] == entry.key);
        expect(record, entry.value, reason: entry.key);
      }
    });
  });

  group('the 5 given records are unchanged (DA2, D-18)', () {
    for (final given in _givenEnglish) {
      test(
        '${given['id']}: English, category, time and read flag match the brief',
        () {
          final record = seed.singleWhere((r) => r['id'] == given['id']);
          for (final entry in given.entries) {
            expect(
              record[entry.key],
              entry.value,
              reason: '${given['id']} ${entry.key}',
            );
          }
        },
      );
    }

    test('the Bangla is exactly what you supplied in docs/decisions.md', () {
      final supplied = _givenBangla();
      expect(
        supplied.keys,
        unorderedEquals(<String>['n_001', 'n_002', 'n_003', 'n_004', 'n_005']),
      );

      for (final entry in supplied.entries) {
        final record = seed.singleWhere((r) => r['id'] == entry.key);
        expect(
          record['title_bn'],
          entry.value.title,
          reason: '${entry.key} title_bn',
        );
        expect(
          record['body_bn'],
          entry.value.body,
          reason: '${entry.key} body_bn',
        );
      }
    });
  });
}
