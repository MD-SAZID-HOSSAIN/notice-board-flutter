import 'package:notice_board/features/notices/domain/notice_filter.dart';
import 'package:notice_board/features/notices/domain/notices_repository.dart';
import 'package:notice_board/features/notices/domain/notices_snapshot.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notices_controller.g.dart';

/// The notices on screen.
///
/// The first load is the provider's own build, so it starts as loading with no
/// data and ends as data or as an error. A refresh is different: the list stays
/// on screen while it runs, and when it fails the old list stays and the state
/// carries the error next to it (`hasValue` and `hasError` are both true), so the
/// screen can show a snackbar instead of replacing the list with an error page.
@Riverpod(keepAlive: true)
class NoticesController extends _$NoticesController {
  @override
  Future<NoticesSnapshot> build() {
    return ref.watch(noticesRepositoryProvider).fetchNotices();
  }

  /// Fetches again without removing the list from the screen.
  ///
  /// Does nothing while a load or refresh is already running.
  Future<void> refresh() async {
    if (state.isLoading) return;

    // Riverpod keeps the last value while the provider builds again, and keeps
    // it next to the error if the build fails. That is the behaviour wanted here.
    ref.invalidateSelf();
    try {
      await future;
    } catch (_) {
      // The failure is already in `state`. The screen reads it from there.
    }
  }
}

/// The filter chip that is selected.
@riverpod
class SelectedNoticeFilter extends _$SelectedNoticeFilter {
  @override
  NoticeFilter build() => NoticeFilter.all;

  /// Selects [filter]. The open card closes, because it belongs to the list the
  /// user is leaving.
  void select(NoticeFilter filter) {
    if (filter == state) return;
    state = filter;
    ref.read(openNoticeIdProvider.notifier).close();
  }
}

/// The id of the card that is open, or null. At most one card is open.
@riverpod
class OpenNoticeId extends _$OpenNoticeId {
  @override
  String? build() => null;

  /// Opens [id], or closes it when it is already open.
  void toggle(String id) => state = state == id ? null : id;

  void close() => state = null;
}
