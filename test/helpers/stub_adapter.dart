import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// A Dio adapter that answers with whatever the test says, and remembers what
/// it was asked. Use it for answers the real mock would never give.
class StubAdapter implements HttpClientAdapter {
  StubAdapter(this.respond);

  final Future<ResponseBody> Function(RequestOptions options) respond;
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    requests.add(options);
    return respond(options);
  }

  @override
  void close({bool force = false}) {}

  /// A [Dio] on this adapter.
  Dio get dio =>
      Dio(BaseOptions(baseUrl: 'https://mock.notice101.test'))
        ..httpClientAdapter = this;
}

/// A JSON answer.
ResponseBody jsonBody(Object? body, {int status = 200}) =>
    ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );

/// One notice record as the wire carries it.
Map<String, Object?> wireNotice({
  String id = 'n_001',
  String category = 'classes',
  String publishedAt = '09:45:00',
  String? publishedDate = '2026-12-09',
  bool isRead = false,
}) => <String, Object?>{
  'id': id,
  'category': category,
  'title_en': 'Title $id',
  'title_bn': 'শিরোনাম $id',
  'body_en': 'Body $id',
  'body_bn': 'বিষয়বস্তু $id',
  'published_at': publishedAt,
  'published_date': ?publishedDate,
  'is_read': isRead,
};
