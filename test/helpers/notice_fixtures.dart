import 'dart:async';

import 'package:notice_board/features/notices/domain/notice.dart';
import 'package:notice_board/features/notices/domain/notices_exception.dart';
import 'package:notice_board/features/notices/domain/notices_repository.dart';
import 'package:notice_board/features/notices/domain/notices_snapshot.dart';

/// "Now" for the screen tests: Wednesday 9 December 2026, 20:30.
final DateTime testServerTime = DateTime(2026, 12, 9, 20, 30);

/// A notice with a title `Title <id>` and a body `Body <id>` in both languages
/// unless given. Published today at 14:05 unless [publishedAt] says otherwise.
Notice makeNotice(
  String id, {
  NoticeCategory category = NoticeCategory.general,
  bool isRead = false,
  DateTime? publishedAt,
  LocalizedText? title,
  LocalizedText? body,
}) {
  return Notice(
    id: id,
    category: category,
    title: title ?? LocalizedText(en: 'Title $id', bn: 'শিরোনাম $id'),
    body: body ?? LocalizedText(en: 'Body $id', bn: 'বিবরণ $id'),
    publishedAt: publishedAt ?? DateTime(2026, 12, 9, 14, 5),
    isRead: isRead,
  );
}

NoticesSnapshot makeSnapshot(List<Notice> notices) =>
    NoticesSnapshot(serverTime: testServerTime, notices: notices);

/// One save the screen asked for: a single (`id` set) or Mark all read (null).
class SaveCall {
  SaveCall(this.id);

  final String? id;
  final Completer<void> done = Completer<void>();

  bool get isBulk => id == null;
  bool get isOpen => !done.isCompleted;
}

/// A repository whose every fetch and every save waits until the test answers
/// it, so a test can look at the screen while a request is still running.
class ScriptedNoticesRepository implements NoticesRepository {
  final List<Completer<NoticesSnapshot>> fetches =
      <Completer<NoticesSnapshot>>[];

  /// Every save asked for, in order.
  final List<SaveCall> saves = <SaveCall>[];

  int get fetchCount => fetches.length;

  /// The fetches nobody has answered yet.
  Iterable<Completer<NoticesSnapshot>> get _waiting =>
      fetches.where((c) => !c.isCompleted);

  /// The saves nobody has answered yet.
  List<SaveCall> get openSaves => saves.where((s) => s.isOpen).toList();

  @override
  Future<NoticesSnapshot> fetchNotices({bool unreadOnly = false}) {
    final completer = Completer<NoticesSnapshot>();
    fetches.add(completer);
    return completer.future;
  }

  /// Answers the oldest waiting fetch with [notices].
  void answer(List<Notice> notices) =>
      _waiting.first.complete(makeSnapshot(notices));

  /// Fails the oldest waiting fetch.
  void fail([NoticesFailureKind kind = NoticesFailureKind.offline]) =>
      _waiting.first.completeError(NoticesException(kind));

  @override
  Future<void> markRead(String id) {
    final call = SaveCall(id);
    saves.add(call);
    return call.done.future;
  }

  @override
  Future<int> markAllRead() {
    final call = SaveCall(null);
    saves.add(call);
    return call.done.future.then((_) => 0);
  }

  /// Ends [call] with success.
  void succeedSave(SaveCall call) => call.done.complete();

  /// Ends [call] with a failure.
  void failSave(
    SaveCall call, [
    NoticesFailureKind kind = NoticesFailureKind.server,
  ]) => call.done.completeError(NoticesException(kind));
}
