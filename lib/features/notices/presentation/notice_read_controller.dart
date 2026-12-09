import 'package:notice_board/features/notices/domain/notice.dart';
import 'package:notice_board/features/notices/domain/notices_repository.dart';
import 'package:notice_board/features/notices/domain/notices_snapshot.dart';
import 'package:notice_board/features/notices/domain/read_overlay.dart';
import 'package:notice_board/features/notices/presentation/notices_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notice_read_controller.g.dart';

/// Marks notices read and keeps the read state this app has added on top of the
/// list the server sent (see [ReadOverlay]).
///
/// Every method changes the overlay first, so the screen shows the notice as
/// read at once, and then runs the save. A failure takes back only what that
/// save changed. A save never shows an error: the screen reads
/// [ReadOverlay.failed] and says "Couldn't mark as read" in its own words.
@Riverpod(keepAlive: true)
class NoticeReadController extends _$NoticeReadController {
  @override
  ReadOverlay build() {
    // A new list can say that a failed notice is read after all.
    ref.listen(noticesControllerProvider, (previous, next) {
      final snapshot = next.value;
      if (snapshot != null) state = state.reconcile(_serverReadIds(snapshot));
    });
    return ReadOverlay.empty;
  }

  /// The user opened [id]. Marks it read unless that is already settled.
  void markOpened(String id) {
    final notice = _notices.where((n) => n.id == id).firstOrNull;
    if (notice == null) return;
    final started = state.startSingle(id, serverRead: notice.isRead);
    if (started == null) return;
    state = started.state;
    _run(started.opId, () => ref.read(noticesRepositoryProvider).markRead(id));
  }

  /// Mark all read. Does nothing if there is nothing unread or one is running.
  void markAllRead() {
    final snapshot = ref.read(noticesControllerProvider).value;
    if (snapshot == null) return;
    final started = state.startBulk(
      allIds: <String>[for (final n in snapshot.notices) n.id],
      serverReadIds: _serverReadIds(snapshot),
    );
    if (started == null) return;
    state = started.state;
    _run(started.opId, () => ref.read(noticesRepositoryProvider).markAllRead());
  }

  /// The snackbar's Retry: one call for everything that failed.
  ///
  /// After a bulk failure that is one Mark all read. Otherwise it is one save
  /// per failed notice, all started in a single step, so the screen sees the
  /// failed list go from "some" to "none" once and not notice by notice.
  void retry() {
    final plan = state.retryPlan;
    if (plan == null) return;
    if (plan.bulk) {
      markAllRead();
      return;
    }

    var next = state;
    final started = <({int opId, String id})>[];
    for (final id in plan.ids) {
      final notice = _notices.where((n) => n.id == id).firstOrNull;
      if (notice == null) continue;
      final result = next.startSingle(id, serverRead: notice.isRead);
      if (result == null) continue;
      next = result.state;
      started.add((opId: result.opId, id: id));
    }
    state = next;
    for (final save in started) {
      _run(
        save.opId,
        () => ref.read(noticesRepositoryProvider).markRead(save.id),
      );
    }
  }

  Iterable<Notice> get _notices =>
      ref.read(noticesControllerProvider).value?.notices ?? const [];

  Set<String> _serverReadIds(NoticesSnapshot snapshot) => <String>{
    for (final n in snapshot.notices)
      if (n.isRead) n.id,
  };

  bool _serverRead(String id) => _notices.any((n) => n.id == id && n.isRead);

  Future<void> _run(int opId, Future<Object?> Function() save) async {
    var succeeded = true;
    try {
      await save();
    } catch (_) {
      // Whatever went wrong, the screen only needs to know that it did.
      succeeded = false;
    }
    if (!ref.mounted) return;
    state = state.finish(opId, success: succeeded, serverRead: _serverRead);
  }
}

/// The list the screen shows: what the server sent, with every notice this app
/// has marked read (or is marking) shown as read. Null until the first load.
@riverpod
NoticesSnapshot? displayedNotices(Ref ref) {
  final snapshot = ref.watch(noticesControllerProvider).value;
  if (snapshot == null) return null;
  final overlay = ref.watch(noticeReadControllerProvider);
  return snapshot.copyWith(
    notices: [
      for (final notice in snapshot.notices)
        if (!notice.isRead && overlay.covers(notice.id))
          notice.copyWith(isRead: true)
        else
          notice,
    ],
  );
}
