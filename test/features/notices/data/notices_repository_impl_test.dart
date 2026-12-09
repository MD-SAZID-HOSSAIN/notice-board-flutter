import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/features/notices/data/notices_repository_impl.dart';
import 'package:notice_board/features/notices/domain/notice.dart';
import 'package:notice_board/features/notices/domain/notices_exception.dart';

import '../../../helpers/mock_api_harness.dart';
import '../../../helpers/stub_adapter.dart';

/// Matches a [NoticesException] of [kind].
Matcher throwsNotices(NoticesFailureKind kind) =>
    throwsA(isA<NoticesException>().having((e) => e.kind, 'kind', kind));

void main() {
  group('with the mock API behind it', () {
    late MockApiHarness h;
    late NoticesRepositoryImpl repository;

    setUp(() {
      h = MockApiHarness();
      repository = NoticesRepositoryImpl(h.dio);
    });

    test('fetchNotices returns the snapshot, newest first', () async {
      final snapshot = await repository.fetchNotices();

      expect(snapshot.serverTime, DateTime(2026, 12, 9, 20, 30));
      expect(snapshot.notices.map((n) => n.id), <String>[
        'n_002',
        'n_001',
        'n_004',
        'n_003',
        'n_006',
        'n_005',
        'n_008',
        'n_007',
        'n_010',
        'n_009',
        'n_012',
        'n_011',
      ]);
    });

    test('fetchNotices maps a notice completely', () async {
      final snapshot = await repository.fetchNotices();

      final n3 = snapshot.notices.singleWhere((n) => n.id == 'n_003');
      expect(n3.category, NoticeCategory.exams);
      expect(n3.title, const LocalizedText(en: 'Title 3', bn: 'শিরোনাম 3'));
      expect(n3.body, const LocalizedText(en: 'Body 3', bn: 'বিষয়বস্তু 3'));
      expect(n3.publishedAt, DateTime(2026, 12, 8, 10));
      expect(n3.isRead, isFalse);
    });

    test('fetchNotices never returns a notice from the future', () async {
      final snapshot = await repository.fetchNotices();

      expect(
        snapshot.notices.every(
          (n) => !n.publishedAt.isAfter(snapshot.serverTime),
        ),
        isTrue,
      );
    });

    test(
      'fetchNotices(unreadOnly: true) returns only unread notices',
      () async {
        final snapshot = await repository.fetchNotices(unreadOnly: true);

        expect(snapshot.notices, hasLength(9));
        expect(snapshot.notices.every((n) => !n.isRead), isTrue);
      },
    );

    test('markRead is seen by the next fetch', () async {
      await repository.markRead('n_001');

      final snapshot = await repository.fetchNotices();
      expect(
        snapshot.notices.singleWhere((n) => n.id == 'n_001').isRead,
        isTrue,
      );
    });

    test(
      'markAllRead returns how many it changed and everything is read',
      () async {
        expect(await repository.markAllRead(), 9);

        final snapshot = await repository.fetchNotices();
        expect(snapshot.notices.every((n) => n.isRead), isTrue);
      },
    );

    test('a read notice stays read after a restart', () async {
      await repository.markRead('n_001');

      final afterRestart = NoticesRepositoryImpl(h.dioFor(h.newAdapter()));

      final snapshot = await afterRestart.fetchNotices();
      expect(
        snapshot.notices.singleWhere((n) => n.id == 'n_001').isRead,
        isTrue,
      );
    });
  });

  group('failures become NoticesException', () {
    late MockApiHarness h;
    late NoticesRepositoryImpl repository;

    setUp(() {
      h = MockApiHarness();
      repository = NoticesRepositoryImpl(h.dio);
    });

    test('offline: fetch, markRead and markAllRead', () async {
      h.online = false;

      await expectLater(
        repository.fetchNotices(),
        throwsNotices(NoticesFailureKind.offline),
      );
      await expectLater(
        repository.markRead('n_001'),
        throwsNotices(NoticesFailureKind.offline),
      );
      await expectLater(
        repository.markAllRead(),
        throwsNotices(NoticesFailureKind.offline),
      );
    });

    test('a failed load is a server failure, then the retry works', () async {
      h.controls.failNextLoad = true;

      await expectLater(
        repository.fetchNotices(),
        throwsNotices(NoticesFailureKind.server),
      );

      expect((await repository.fetchNotices()).notices, hasLength(12));
    });

    test(
      'a failed save is a server failure and the notice stays unread',
      () async {
        h.controls.failNextSave = true;

        await expectLater(
          repository.markRead('n_001'),
          throwsNotices(NoticesFailureKind.server),
        );

        final snapshot = await repository.fetchNotices();
        expect(
          snapshot.notices.singleWhere((n) => n.id == 'n_001').isRead,
          isFalse,
        );
      },
    );

    test('a failed mark-all is a server failure', () async {
      h.controls.failNextSave = true;

      await expectLater(
        repository.markAllRead(),
        throwsNotices(NoticesFailureKind.server),
      );
    });

    test('an unknown id is a server failure (404)', () async {
      await expectLater(
        repository.markRead('n_999'),
        throwsNotices(NoticesFailureKind.server),
      );
    });

    test('a storage error is unexpected', () async {
      h.store.failSaves = true;

      await expectLater(
        repository.markRead('n_001'),
        throwsNotices(NoticesFailureKind.unexpected),
      );
    });

    test('the exception shows no raw error text', () async {
      h.controls.failNextLoad = true;

      try {
        await repository.fetchNotices();
        fail('should have thrown');
      } on NoticesException catch (e) {
        expect(e.toString(), 'NoticesException(server)');
        expect(
          e.cause,
          isA<DioException>(),
          reason: 'kept for logs, never shown',
        );
      }
    });
  });

  group('what it asks for', () {
    test('GET /notices has no filter by default', () async {
      final stub = StubAdapter(
        (_) async => jsonBody(<String, Object?>{
          'server_time': '2026-12-09T20:30:00',
          'notices': <Object?>[],
        }),
      );

      await NoticesRepositoryImpl(stub.dio).fetchNotices();

      expect(stub.requests.single.method, 'GET');
      expect(stub.requests.single.uri.path, '/notices');
      expect(stub.requests.single.uri.queryParameters, isEmpty);
    });

    test('unreadOnly sends ?filter=unread', () async {
      final stub = StubAdapter(
        (_) async => jsonBody(<String, Object?>{
          'server_time': '2026-12-09T20:30:00',
          'notices': <Object?>[],
        }),
      );

      await NoticesRepositoryImpl(stub.dio).fetchNotices(unreadOnly: true);

      expect(stub.requests.single.uri.queryParameters, <String, String>{
        'filter': 'unread',
      });
    });

    test('markRead posts to /notices/{id}/read, with the id escaped', () async {
      final stub = StubAdapter((options) async {
        final id = options.uri.pathSegments[1];
        return jsonBody(<String, Object?>{
          'id': Uri.decodeComponent(id),
          'is_read': true,
        });
      });

      await NoticesRepositoryImpl(stub.dio).markRead('a b/c');

      expect(stub.requests.single.method, 'POST');
      expect(stub.requests.single.uri.path, '/notices/a%20b%2Fc/read');
    });

    test('markAllRead posts to /notices/read-all', () async {
      final stub = StubAdapter(
        (_) async => jsonBody(<String, Object?>{'updated': 3}),
      );

      expect(await NoticesRepositoryImpl(stub.dio).markAllRead(), 3);

      expect(stub.requests.single.method, 'POST');
      expect(stub.requests.single.uri.path, '/notices/read-all');
    });
  });

  group('ordering', () {
    test(
      'sorts whatever order the server sends, ties by id descending',
      () async {
        final stub = StubAdapter(
          (_) async => jsonBody(<String, Object?>{
            'server_time': '2026-12-09T20:30:00',
            'notices': <Object?>[
              wireNotice(id: 'n_001', publishedDate: '2026-12-01'),
              wireNotice(id: 'n_002', publishedDate: '2026-12-09'),
              wireNotice(id: 'n_003', publishedDate: '2026-12-09'),
            ],
          }),
        );

        final snapshot = await NoticesRepositoryImpl(stub.dio).fetchNotices();

        expect(snapshot.notices.map((n) => n.id), <String>[
          'n_003',
          'n_002',
          'n_001',
        ]);
      },
    );

    test(
      'a record with no published_date takes the date of server_time',
      () async {
        final stub = StubAdapter(
          (_) async => jsonBody(<String, Object?>{
            'server_time': '2026-12-09T20:30:00',
            'notices': <Object?>[wireNotice(publishedDate: null)],
          }),
        );

        final snapshot = await NoticesRepositoryImpl(stub.dio).fetchNotices();

        expect(
          snapshot.notices.single.publishedAt,
          DateTime(2026, 12, 9, 9, 45),
        );
      },
    );
  });

  group('answers it cannot trust are unexpected failures', () {
    Future<Object?> fetchWith(Object? body) =>
        NoticesRepositoryImpl(StubAdapter((_) async => jsonBody(body)).dio)
            .fetchNotices();

    test('a body that is not an object', () async {
      await expectLater(
        fetchWith(<Object?>[]),
        throwsNotices(NoticesFailureKind.unexpected),
      );
    });

    test('a missing notices list', () async {
      await expectLater(
        fetchWith(<String, Object?>{'server_time': '2026-12-09T20:30:00'}),
        throwsNotices(NoticesFailureKind.unexpected),
      );
    });

    test('a bad server_time', () async {
      await expectLater(
        fetchWith(<String, Object?>{
          'server_time': 'soon',
          'notices': <Object?>[],
        }),
        throwsNotices(NoticesFailureKind.unexpected),
      );
    });

    test('a record with a bad published_at', () async {
      await expectLater(
        fetchWith(<String, Object?>{
          'server_time': '2026-12-09T20:30:00',
          'notices': <Object?>[wireNotice(publishedAt: '4pm')],
        }),
        throwsNotices(NoticesFailureKind.unexpected),
      );
    });

    test('markRead answered for another id', () async {
      final stub = StubAdapter(
        (_) async =>
            jsonBody(<String, Object?>{'id': 'n_002', 'is_read': true}),
      );

      await expectLater(
        NoticesRepositoryImpl(stub.dio).markRead('n_001'),
        throwsNotices(NoticesFailureKind.unexpected),
      );
    });

    test('markRead answered is_read false', () async {
      final stub = StubAdapter(
        (_) async =>
            jsonBody(<String, Object?>{'id': 'n_001', 'is_read': false}),
      );

      await expectLater(
        NoticesRepositoryImpl(stub.dio).markRead('n_001'),
        throwsNotices(NoticesFailureKind.unexpected),
      );
    });

    test('markAllRead answered without a count', () async {
      final stub = StubAdapter((_) async => jsonBody(<String, Object?>{}));

      await expectLater(
        NoticesRepositoryImpl(stub.dio).markAllRead(),
        throwsNotices(NoticesFailureKind.unexpected),
      );
    });
  });

  group('how Dio failures are sorted', () {
    NoticesRepositoryImpl failingWith(DioExceptionType type) =>
        NoticesRepositoryImpl(
          StubAdapter(
            (options) async =>
                throw DioException(requestOptions: options, type: type),
          ).dio,
        );

    final expected = <DioExceptionType, NoticesFailureKind>{
      DioExceptionType.connectionError: NoticesFailureKind.offline,
      DioExceptionType.connectionTimeout: NoticesFailureKind.offline,
      DioExceptionType.sendTimeout: NoticesFailureKind.offline,
      DioExceptionType.receiveTimeout: NoticesFailureKind.offline,
      DioExceptionType.badResponse: NoticesFailureKind.server,
      DioExceptionType.badCertificate: NoticesFailureKind.unexpected,
      DioExceptionType.transformTimeout: NoticesFailureKind.unexpected,
      DioExceptionType.cancel: NoticesFailureKind.unexpected,
      DioExceptionType.unknown: NoticesFailureKind.unexpected,
    };

    for (final entry in expected.entries) {
      test('${entry.key.name} is ${entry.value.name}', () async {
        await expectLater(
          failingWith(entry.key).fetchNotices(),
          throwsNotices(entry.value),
        );
      });
    }
  });
}
