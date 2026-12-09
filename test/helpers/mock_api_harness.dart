import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/features/notices/data/mock/mock_api_config.dart';
import 'package:notice_board/features/notices/data/mock/mock_api_controls.dart';
import 'package:notice_board/features/notices/data/mock/mock_notices_adapter.dart';
import 'package:notice_board/features/notices/data/read_state_store.dart';

/// Base URL for the fake API. `.test` is reserved, so nothing can resolve it.
const String kTestBaseUrl = 'https://mock.notice101.test';

/// A seed file with [count] notices `n_001`, `n_002`, ...
///
/// Notice `i` (0-based) is published at `08:00:00 + i hours`, so with the
/// default clock (20:30) none is later than the server. The notices at the
/// positions in [readPositions] start as read, like n_002, n_004 and n_005 in
/// the brief.
String testSeed({
  int count = 12,
  Set<int> readPositions = const <int>{1, 3, 4},
}) {
  const categories = <String>['classes', 'general', 'exams'];
  final records = <Map<String, Object?>>[
    for (var i = 0; i < count; i++)
      <String, Object?>{
        'id': 'n_${(i + 1).toString().padLeft(3, '0')}',
        'category': categories[i % categories.length],
        'title_en': 'Title ${i + 1}',
        'title_bn': 'শিরোনাম ${i + 1}',
        'body_en': 'Body ${i + 1}',
        'body_bn': 'বিষয়বস্তু ${i + 1}',
        'published_at': '${(8 + i).toString().padLeft(2, '0')}:00:00',
        'is_read': readPositions.contains(i),
      },
  ];
  return jsonEncode(<String, Object?>{'notices': records});
}

/// A read-state store in memory that counts what is asked of it.
class InMemoryReadStateStore implements ReadStateStore {
  InMemoryReadStateStore([Set<String> initial = const <String>{}])
    : saved = Set<String>.of(initial);

  Set<String> saved;
  int loadCalls = 0;
  int saveCalls = 0;

  /// While true, [save] throws, like a full disk.
  bool failSaves = false;

  @override
  Future<Set<String>> load() async {
    loadCalls++;
    return Set<String>.of(saved);
  }

  @override
  Future<void> save(Set<String> readIds) async {
    saveCalls++;
    if (failSaves) throw StateError('disk full');
    // A real write takes time; this lets two saves overlap if nothing stops it.
    await Future<void>.delayed(Duration.zero);
    saved = Set<String>.of(readIds);
  }
}

/// A mock API wired to fakes: no real waiting, no network, no disk.
class MockApiHarness {
  MockApiHarness({
    int count = 12,
    Set<int> readPositions = const <int>{1, 3, 4},
    Set<String> persisted = const <String>{},
    DateTime? now,
    this.online = true,
    this.config = const MockApiConfig(),
  }) : seed = testSeed(count: count, readPositions: readPositions),
       store = InMemoryReadStateStore(persisted),
       now = now ?? DateTime(2026, 12, 9, 20, 30);

  final String seed;
  final InMemoryReadStateStore store;
  final MockApiControls controls = MockApiControls();
  final MockApiConfig config;

  /// Every delay the mock was asked to wait, in order. Nothing really waits.
  final List<Duration> delays = <Duration>[];

  bool online;
  DateTime now;

  /// Builds an adapter on the same store, as if the app had restarted.
  MockNoticesAdapter newAdapter() => MockNoticesAdapter(
    loadSeed: () async => seed,
    store: store,
    isOnline: () async => online,
    clock: () => now,
    config: config,
    controls: controls,
    delay: (duration) async => delays.add(duration),
  );

  late final MockNoticesAdapter adapter = newAdapter();

  Dio dioFor(MockNoticesAdapter adapter) =>
      Dio(BaseOptions(baseUrl: kTestBaseUrl))..httpClientAdapter = adapter;

  late final Dio dio = dioFor(adapter);

  Future<Map<String, dynamic>> get(
    String path, {
    Dio? client,
    Map<String, Object?>? query,
  }) async {
    final response = await (client ?? dio).get<Map<String, dynamic>>(
      path,
      queryParameters: query,
    );
    return response.data!;
  }

  Future<Map<String, dynamic>> post(String path, {Dio? client}) async {
    final response = await (client ?? dio).post<Map<String, dynamic>>(path);
    return response.data!;
  }

  /// The `notices` of `GET /notices`, keyed by id.
  Future<Map<String, Map<String, dynamic>>> noticesById({
    Dio? client,
    bool unread = false,
  }) async {
    final body = await get(
      '/notices',
      client: client,
      query: unread ? <String, Object?>{'filter': 'unread'} : null,
    );
    return <String, Map<String, dynamic>>{
      for (final n in body['notices'] as List<dynamic>)
        (n as Map<String, dynamic>)['id'] as String: n,
    };
  }
}

/// Matches a [DioException] that carries an HTTP [status].
Matcher throwsStatus(int status) => throwsA(
  isA<DioException>()
      .having((e) => e.type, 'type', DioExceptionType.badResponse)
      .having((e) => e.response?.statusCode, 'status', status),
);
