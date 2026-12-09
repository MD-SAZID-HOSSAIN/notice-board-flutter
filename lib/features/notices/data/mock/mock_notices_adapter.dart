import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:notice_board/features/notices/data/dto/notice_dto.dart';
import 'package:notice_board/features/notices/data/mock/mock_api_config.dart';
import 'package:notice_board/features/notices/data/mock/mock_api_controls.dart';
import 'package:notice_board/features/notices/data/mock/published_dates.dart';
import 'package:notice_board/features/notices/data/read_state_store.dart';
import 'package:notice_board/features/notices/data/wire_format.dart';

/// Reads the seed JSON: `{ "notices": [ ... ] }`.
typedef SeedLoader = Future<String> Function();

/// Whether the device is online (see `deviceIsOnline`).
typedef OnlineCheck = Future<bool> Function();

/// Waits for [duration]. Tests replace this so nothing really waits.
typedef Delay = Future<void> Function(Duration duration);

/// A fake server behind Dio's [HttpClientAdapter] (M1).
///
/// | Call | Answer |
/// |---|---|
/// | `GET /notices` | 200 `{ server_time, notices }`, all notices |
/// | `GET /notices?filter=unread` | 200 same shape, only `is_read: false` |
/// | `POST /notices/{id}/read` | 200 `{ id, is_read: true }` |
/// | `POST /notices/read-all` | 200 `{ updated: <count> }` |
///
/// The mock owns the read flags. It loads the saved ones from [ReadStateStore]
/// before it answers its first request, keeps them in memory, and writes them
/// back only after a save has succeeded, so a failed save leaves no trace.
class MockNoticesAdapter implements HttpClientAdapter {
  MockNoticesAdapter({
    required this._loadSeed,
    required this._store,
    required this._isOnline,
    DateTime Function()? clock,
    this._config = const MockApiConfig(),
    this._controls,
    Delay? delay,
  }) : _clock = clock ?? DateTime.now,
       _delay = delay ?? Future<void>.delayed;

  final SeedLoader _loadSeed;
  final ReadStateStore _store;
  final OnlineCheck _isOnline;
  final DateTime Function() _clock;
  final MockApiConfig _config;
  final MockApiControls? _controls;
  final Delay _delay;

  Future<void>? _ready;
  List<_SeedNotice> _seed = const <_SeedNotice>[];
  Set<String> _readIds = <String>{};
  Future<void> _lastWrite = Future<void>.value();

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    // Offline fails at once, like a real connection error, with no delay.
    if (!await _isOnline()) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'No internet connection.',
      );
    }

    final segments = options.uri.pathSegments;
    final isGet = options.method.toUpperCase() == 'GET';
    final isPost = options.method.toUpperCase() == 'POST';

    if (isGet && segments.length == 1 && segments[0] == 'notices') {
      return _loadNotices(options.uri.queryParameters['filter']);
    }
    if (isPost &&
        segments.length == 2 &&
        segments[0] == 'notices' &&
        segments[1] == 'read-all') {
      return _markAllRead();
    }
    if (isPost &&
        segments.length == 3 &&
        segments[0] == 'notices' &&
        segments[2] == 'read') {
      return _markRead(segments[1]);
    }
    return _json(404, <String, Object?>{'error': 'not_found'});
  }

  @override
  void close({bool force = false}) {}

  Future<ResponseBody> _loadNotices(String? filter) async {
    if (filter != null && filter != 'unread') {
      return _json(400, <String, Object?>{'error': 'unknown_filter'});
    }

    // The debug switch is read when the request starts. A failure goes first.
    final fail = _controls?.takeFailNextLoad() ?? false;
    final empty = !fail && (_controls?.takeEmptyNextLoad() ?? false);

    await _ensureReady();
    await _delay(_config.loadDelay);
    if (fail) return _failure();

    final serverTime = _serverTime();
    final visible = <_SeedNotice>[];
    // EMPTY-STATE SWITCH: comment out the next line to get an empty response.
    visible.addAll(_seed);
    if (empty) visible.clear();

    final notices = <NoticeDto>[
      for (final seed in visible)
        seed.toWire(
          serverTime: serverTime,
          isRead: _readIds.contains(seed.dto.id),
        ),
      // The filter runs on what is left, after dates are set by seed position.
    ].where((notice) => filter != 'unread' || !notice.isRead).toList();

    return _json(
      200,
      NoticesResponseDto(
        serverTime: formatServerTime(serverTime),
        notices: notices,
      ).toJson(),
    );
  }

  Future<ResponseBody> _markRead(String id) async {
    final fail = _controls?.takeFailNextSave() ?? false;

    await _ensureReady();
    await _delay(_config.saveDelay);
    if (fail) return _failure();
    if (!_seed.any((seed) => seed.dto.id == id)) {
      return _json(404, <String, Object?>{'error': 'not_found'});
    }

    await _serialized(() async {
      if (_readIds.contains(id)) return;
      final next = <String>{..._readIds, id};
      // Store first, then memory: a failed write must not leave a half-read notice.
      await _store.save(next);
      _readIds = next;
    });

    return _json(200, MarkReadResponseDto(id: id, isRead: true).toJson());
  }

  Future<ResponseBody> _markAllRead() async {
    final fail = _controls?.takeFailNextSave() ?? false;

    await _ensureReady();
    await _delay(_config.saveDelay);
    if (fail) return _failure();

    final updated = await _serialized(() async {
      final everyId = <String>{for (final seed in _seed) seed.dto.id};
      final newlyRead = everyId.difference(_readIds);
      if (newlyRead.isEmpty) return 0;
      final next = <String>{..._readIds, ...everyId};
      await _store.save(next);
      _readIds = next;
      return newlyRead.length;
    });

    return _json(200, MarkAllReadResponseDto(updated: updated).toJson());
  }

  /// Loads the seed and the saved read flags, once, before the first answer.
  Future<void> _ensureReady() => _ready ??= _initialise();

  Future<void> _initialise() async {
    final decoded = jsonDecode(await _loadSeed()) as Map<String, dynamic>;
    final records = (decoded['notices'] as List<dynamic>)
        .cast<Map<String, dynamic>>();
    _seed = <_SeedNotice>[
      for (var i = 0; i < records.length; i++)
        _SeedNotice(position: i, dto: NoticeDto.fromJson(records[i])),
    ];

    final saved = await _store.load();
    _readIds = <String>{
      for (final seed in _seed)
        if (seed.dto.isRead) seed.dto.id,
      ...saved,
    };
  }

  /// Runs [action] after every earlier write has finished, so two saves that
  /// overlap cannot overwrite each other's flags in storage.
  Future<T> _serialized<T>(Future<T> Function() action) {
    final run = _lastWrite.then((_) => action());
    _lastWrite = run.then<void>((_) {}, onError: (Object _) {});
    return run;
  }

  /// The server clock, to the second, in local time.
  DateTime _serverTime() {
    final now = _clock().toLocal();
    return DateTime(
      now.year,
      now.month,
      now.day,
      now.hour,
      now.minute,
      now.second,
    );
  }

  ResponseBody _failure() =>
      _json(500, <String, Object?>{'error': 'simulated_failure'});

  ResponseBody _json(int status, Object body) => ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: <String, List<String>>{
      Headers.contentTypeHeader: <String>[Headers.jsonContentType],
    },
  );
}

/// A record from the seed file and where it sits in that file.
class _SeedNotice {
  const _SeedNotice({required this.position, required this.dto});

  /// 0-based position in the seed file. It, not the position in a filtered
  /// list, decides the date, so the Unread list never moves a notice's date.
  final int position;
  final NoticeDto dto;

  NoticeDto toWire({required DateTime serverTime, required bool isRead}) {
    final published = publishedAtFor(
      position: position,
      time: dto.publishedAt,
      serverTime: serverTime,
    );
    return dto.copyWith(publishedDate: formatDate(published), isRead: isRead);
  }
}
