import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/features/notices/data/mock/mock_api_config.dart';
import 'package:notice_board/features/notices/data/wire_format.dart';

import '../../../../helpers/mock_api_harness.dart';

void main() {
  group('defaults', () {
    test('load takes 5 s and save takes 500 ms (D-01)', () {
      const config = MockApiConfig();
      expect(config.loadDelay, const Duration(seconds: 5));
      expect(config.saveDelay, const Duration(milliseconds: 500));
    });
  });

  group('GET /notices', () {
    test(
      'answers 200 with { server_time, notices } and all 12 notices',
      () async {
        final h = MockApiHarness();

        final response = await h.dio.get<Map<String, dynamic>>('/notices');

        expect(response.statusCode, 200);
        final body = response.data!;
        expect(body.keys, unorderedEquals(<String>['server_time', 'notices']));
        expect(body['server_time'], '2026-12-09T20:30:00');
        expect(body['notices'], hasLength(12));
      },
    );

    test('keeps the seed fields and adds published_date', () async {
      final h = MockApiHarness();

      final n1 = (await h.noticesById())['n_001']!;

      expect(n1, <String, Object?>{
        'id': 'n_001',
        'category': 'classes',
        'title_en': 'Title 1',
        'title_bn': 'শিরোনাম 1',
        'body_en': 'Body 1',
        'body_bn': 'বিষয়বস্তু 1',
        'published_at': '08:00:00',
        'published_date': '2026-12-09',
        'is_read': false,
      });
    });

    test('starts with the read flags from the seed', () async {
      final h = MockApiHarness();

      final all = await h.noticesById();

      final read = all.values
          .where((n) => n['is_read'] == true)
          .map((n) => n['id']);
      expect(read, unorderedEquals(<String>['n_002', 'n_004', 'n_005']));
    });

    test(
      'dates follow the position rule: i ~/ 2 days before server_time',
      () async {
        final h = MockApiHarness();

        final all = await h.noticesById();

        String dateOf(String id) => all[id]!['published_date'] as String;
        expect(dateOf('n_001'), '2026-12-09');
        expect(dateOf('n_002'), '2026-12-09');
        expect(dateOf('n_003'), '2026-12-08');
        expect(dateOf('n_004'), '2026-12-08');
        expect(dateOf('n_011'), '2026-12-04');
        expect(dateOf('n_012'), '2026-12-04');
      },
    );

    test(
      'nothing is later than server_time, even early in the morning',
      () async {
        final h = MockApiHarness(now: DateTime(2026, 12, 9, 7));

        final body = await h.get('/notices');
        final serverTime = parseServerTime(body['server_time'] as String);

        for (final n
            in (body['notices'] as List<dynamic>)
                .cast<Map<String, dynamic>>()) {
          final date = parseDate(n['published_date'] as String);
          final time = parseClockTime(n['published_at'] as String);
          final published = DateTime(
            date.year,
            date.month,
            date.day,
            time.hour,
            time.minute,
            time.second,
          );
          expect(
            published.isAfter(serverTime),
            isFalse,
            reason: '${n['id']} $published',
          );
        }
      },
    );

    test('waits the load delay before answering', () async {
      final h = MockApiHarness();

      await h.get('/notices');

      expect(h.delays, <Duration>[const Duration(seconds: 5)]);
    });

    test('the delays are configurable', () async {
      final h = MockApiHarness(
        config: const MockApiConfig(
          loadDelay: Duration(milliseconds: 20),
          saveDelay: Duration(milliseconds: 7),
        ),
      );

      await h.get('/notices');
      await h.post('/notices/n_001/read');

      expect(h.delays, <Duration>[
        const Duration(milliseconds: 20),
        const Duration(milliseconds: 7),
      ]);
    });

    test('answers JSON', () async {
      final h = MockApiHarness();

      final response = await h.dio.get<Map<String, dynamic>>('/notices');

      expect(
        response.headers.value(Headers.contentTypeHeader),
        contains('application/json'),
      );
    });
  });

  group('GET /notices?filter=unread', () {
    test('returns only the unread notices, same shape', () async {
      final h = MockApiHarness();

      final body = await h.get(
        '/notices',
        query: <String, Object?>{'filter': 'unread'},
      );

      expect(body.keys, unorderedEquals(<String>['server_time', 'notices']));
      final notices = (body['notices'] as List<dynamic>)
          .cast<Map<String, dynamic>>();
      expect(notices, hasLength(9));
      expect(notices.every((n) => n['is_read'] == false), isTrue);
      expect(notices.map((n) => n['id']), isNot(contains('n_002')));
    });

    test('keeps each notice on the same date as the full list', () async {
      final h = MockApiHarness();

      final all = await h.noticesById();
      final unread = await h.noticesById(unread: true);

      for (final entry in unread.entries) {
        expect(
          entry.value['published_date'],
          all[entry.key]!['published_date'],
        );
      }
    });

    test('an unknown filter is a 400', () async {
      final h = MockApiHarness();

      await expectLater(
        h.get('/notices', query: <String, Object?>{'filter': 'bogus'}),
        throwsStatus(400),
      );
    });
  });

  group('POST /notices/{id}/read', () {
    test('answers 200 { id, is_read: true } after the save delay', () async {
      final h = MockApiHarness();

      final response = await h.dio.post<Map<String, dynamic>>(
        '/notices/n_001/read',
      );

      expect(response.statusCode, 200);
      expect(response.data, <String, Object?>{'id': 'n_001', 'is_read': true});
      expect(h.delays, <Duration>[const Duration(milliseconds: 500)]);
    });

    test('the next GET returns the new state, in both lists', () async {
      final h = MockApiHarness();

      await h.post('/notices/n_001/read');

      expect((await h.noticesById())['n_001']!['is_read'], isTrue);
      expect(
        (await h.noticesById(unread: true)).keys,
        isNot(contains('n_001')),
      );
    });

    test('saves the read flags to storage only after the success', () async {
      final h = MockApiHarness();
      expect(h.store.saveCalls, 0);

      await h.post('/notices/n_001/read');

      expect(
        h.store.saved,
        containsAll(<String>['n_001', 'n_002', 'n_004', 'n_005']),
      );
      expect(h.store.saveCalls, 1);
    });

    test(
      'reading an already-read notice is a 200 and writes nothing',
      () async {
        final h = MockApiHarness();

        final body = await h.post('/notices/n_002/read');

        expect(body, <String, Object?>{'id': 'n_002', 'is_read': true});
        expect(h.store.saveCalls, 0);
      },
    );

    test('an unknown id is a 404 and nothing is saved', () async {
      final h = MockApiHarness();

      await expectLater(h.post('/notices/n_999/read'), throwsStatus(404));

      expect(h.store.saveCalls, 0);
    });
  });

  group('POST /notices/read-all', () {
    test(
      'answers 200 { updated: <count> } with the number it changed',
      () async {
        final h = MockApiHarness();

        final response = await h.dio.post<Map<String, dynamic>>(
          '/notices/read-all',
        );

        expect(response.statusCode, 200);
        expect(response.data, <String, Object?>{'updated': 9});
        expect(h.delays, <Duration>[const Duration(milliseconds: 500)]);
      },
    );

    test(
      'everything is read afterwards and the unread list is empty',
      () async {
        final h = MockApiHarness();

        await h.post('/notices/read-all');

        final all = await h.noticesById();
        expect(all.values.every((n) => n['is_read'] == true), isTrue);
        expect(await h.noticesById(unread: true), isEmpty);
      },
    );

    test('counts only the notices it changed', () async {
      final h = MockApiHarness();
      await h.post('/notices/n_001/read');

      expect(await h.post('/notices/read-all'), <String, Object?>{
        'updated': 8,
      });
    });

    test('a second read-all updates 0 and writes nothing', () async {
      final h = MockApiHarness();
      await h.post('/notices/read-all');
      final writes = h.store.saveCalls;

      expect(await h.post('/notices/read-all'), <String, Object?>{
        'updated': 0,
      });
      expect(h.store.saveCalls, writes);
    });

    test('saves every id to storage after the success', () async {
      final h = MockApiHarness();

      await h.post('/notices/read-all');

      expect(h.store.saved, hasLength(12));
    });
  });

  group('read state survives a restart (D-11)', () {
    test('a notice read before the restart is read after it', () async {
      final h = MockApiHarness();
      await h.post('/notices/n_001/read');

      final afterRestart = h.dioFor(h.newAdapter());

      expect(
        (await h.noticesById(client: afterRestart))['n_001']!['is_read'],
        isTrue,
      );
    });

    test('a read-all before the restart is read after it', () async {
      final h = MockApiHarness();
      await h.post('/notices/read-all');

      final afterRestart = h.dioFor(h.newAdapter());

      expect(await h.noticesById(client: afterRestart, unread: true), isEmpty);
    });

    test(
      'saved flags are loaded into memory before the first GET is answered',
      () async {
        final h = MockApiHarness(persisted: <String>{'n_003'});
        expect(
          h.store.loadCalls,
          0,
          reason: 'nothing is loaded until it is needed',
        );

        final first = await h.noticesById();

        expect(
          first['n_003']!['is_read'],
          isTrue,
          reason: 'restored from storage',
        );
        expect(h.store.loadCalls, 1);
      },
    );

    test('storage is loaded once, not on every request', () async {
      final h = MockApiHarness();

      await h.get('/notices');
      await h.get('/notices');
      await h.post('/notices/n_001/read');

      expect(h.store.loadCalls, 1);
    });

    test('with nothing saved, the seed read flags apply', () async {
      final h = MockApiHarness();

      final read = (await h.noticesById()).values.where(
        (n) => n['is_read'] == true,
      );

      expect(
        read.map((n) => n['id']),
        unorderedEquals(<String>['n_002', 'n_004', 'n_005']),
      );
    });

    test('two saves in flight at once do not lose each other', () async {
      final h = MockApiHarness();

      await Future.wait(<Future<Map<String, dynamic>>>[
        h.post('/notices/n_001/read'),
        h.post('/notices/n_003/read'),
      ]);

      expect(h.store.saved, containsAll(<String>['n_001', 'n_003']));
    });
  });

  group('offline (D-02)', () {
    for (final entry in <String, Future<Object?> Function(MockApiHarness)>{
      'GET /notices': (h) => h.get('/notices'),
      'GET /notices?filter=unread': (h) =>
          h.get('/notices', query: <String, Object?>{'filter': 'unread'}),
      'POST /notices/{id}/read': (h) => h.post('/notices/n_001/read'),
      'POST /notices/read-all': (h) => h.post('/notices/read-all'),
    }.entries) {
      test('${entry.key} throws a Dio connection error at once', () async {
        final h = MockApiHarness(online: false);

        await expectLater(
          entry.value(h),
          throwsA(
            isA<DioException>().having(
              (e) => e.type,
              'type',
              DioExceptionType.connectionError,
            ),
          ),
        );

        expect(h.delays, isEmpty, reason: 'it fails without the delay');
        expect(h.store.saveCalls, 0);
      });
    }

    test('is checked on every request, so coming back online works', () async {
      final h = MockApiHarness(online: false);
      await expectLater(h.get('/notices'), throwsA(isA<DioException>()));

      h.online = true;

      expect(await h.noticesById(), hasLength(12));
    });

    test('an offline request does not use up a debug switch', () async {
      final h = MockApiHarness(online: false)..controls.failNextLoad = true;
      await expectLater(h.get('/notices'), throwsA(isA<DioException>()));

      h.online = true;

      await expectLater(h.get('/notices'), throwsStatus(500));
    });
  });

  group('debug switch (D-03)', () {
    test(
      'failNextLoad fails one load with a 500, then loads work again',
      () async {
        final h = MockApiHarness()..controls.failNextLoad = true;

        await expectLater(h.get('/notices'), throwsStatus(500));
        expect(h.controls.failNextLoad, isFalse);
        expect(await h.noticesById(), hasLength(12));
      },
    );

    test('a failed load still waits the load delay first', () async {
      final h = MockApiHarness()..controls.failNextLoad = true;

      await expectLater(h.get('/notices'), throwsStatus(500));

      expect(h.delays, <Duration>[const Duration(seconds: 5)]);
    });

    test('failNextLoad also covers the unread list', () async {
      final h = MockApiHarness()..controls.failNextLoad = true;

      await expectLater(
        h.get('/notices', query: <String, Object?>{'filter': 'unread'}),
        throwsStatus(500),
      );
    });

    test('failNextSave fails one save, which changes nothing', () async {
      final h = MockApiHarness()..controls.failNextSave = true;

      await expectLater(h.post('/notices/n_001/read'), throwsStatus(500));

      expect(h.controls.failNextSave, isFalse);
      expect((await h.noticesById())['n_001']!['is_read'], isFalse);
      expect(
        h.store.saveCalls,
        0,
        reason: 'nothing is stored after a failed save',
      );
    });

    test('after a failed save the same save works', () async {
      final h = MockApiHarness()..controls.failNextSave = true;
      await expectLater(h.post('/notices/n_001/read'), throwsStatus(500));

      await h.post('/notices/n_001/read');

      expect((await h.noticesById())['n_001']!['is_read'], isTrue);
      expect(h.store.saved, contains('n_001'));
    });

    test('failNextSave also fails read-all, which changes nothing', () async {
      final h = MockApiHarness()..controls.failNextSave = true;

      await expectLater(h.post('/notices/read-all'), throwsStatus(500));

      expect(await h.noticesById(unread: true), hasLength(9));
      expect(h.store.saveCalls, 0);
    });

    test('a load switch does not break a save, and a save switch does not break a load', () async {
      final h = MockApiHarness()
        ..controls.failNextLoad = true
        ..controls.failNextSave = true;

      await expectLater(h.get('/notices'), throwsStatus(500));
      await expectLater(h.post('/notices/n_001/read'), throwsStatus(500));
    });

    test('emptyNextLoad answers one empty list, then the real one', () async {
      final h = MockApiHarness()..controls.emptyNextLoad = true;

      final empty = await h.get('/notices');
      final full = await h.get('/notices');

      expect(empty['notices'], isEmpty);
      expect(empty['server_time'], '2026-12-09T20:30:00');
      expect(h.controls.emptyNextLoad, isFalse);
      expect(full['notices'], hasLength(12));
    });

    test('when both a failure and an empty list are asked for, the failure goes first', () async {
      final h = MockApiHarness()
        ..controls.failNextLoad = true
        ..controls.emptyNextLoad = true;

      await expectLater(h.get('/notices'), throwsStatus(500));

      expect((await h.get('/notices'))['notices'], isEmpty);
    });

    test(
      'a failed save leaves the read flags of earlier saves alone',
      () async {
        final h = MockApiHarness();
        await h.post('/notices/n_001/read');
        h.controls.failNextSave = true;
        await expectLater(h.post('/notices/n_003/read'), throwsStatus(500));

        final all = await h.noticesById();

        expect(all['n_001']!['is_read'], isTrue);
        expect(all['n_003']!['is_read'], isFalse);
      },
    );
  });

  group('storage failures', () {
    test(
      'if storing the flag fails, the save fails and the notice stays unread',
      () async {
        final h = MockApiHarness();
        h.store.failSaves = true;

        await expectLater(
          h.post('/notices/n_001/read'),
          throwsA(isA<DioException>()),
        );

        h.store.failSaves = false;
        expect((await h.noticesById())['n_001']!['is_read'], isFalse);
      },
    );
  });

  group('other requests', () {
    test('an unknown path is a 404', () async {
      final h = MockApiHarness();

      await expectLater(h.get('/nothing'), throwsStatus(404));
    });

    test('a wrong method is a 404', () async {
      final h = MockApiHarness();

      await expectLater(h.post('/notices'), throwsStatus(404));
    });
  });

  group('the empty-state line (D-04)', () {
    test(
      'one marker comment sits right above one whole line to comment out',
      () {
        final source = File(
          'lib/features/notices/data/mock/mock_notices_adapter.dart',
        ).readAsLinesSync();

        final markers = <int>[
          for (var i = 0; i < source.length; i++)
            if (source[i].contains('EMPTY-STATE SWITCH')) i,
        ];

        expect(markers, hasLength(1));
        expect(source[markers.single], contains('comment out the next line'));
        expect(
          source[markers.single + 1].trim(),
          'visible.addAll(_seed);',
          reason:
              'a whole statement on a single line, so commenting it out is one '
              'edit; make sure dart format does not split it',
        );
      },
    );
  });
}
