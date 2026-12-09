import 'package:notice_board/features/notices/domain/notices_snapshot.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notices_repository.g.dart';

/// What the screens may ask of the notice data.
///
/// This is the seam between `presentation` and `data`. Screens depend on this
/// type only and never import the data layer. Every method throws a
/// `NoticesException` when it fails and nothing else.
abstract interface class NoticesRepository {
  /// All notices, newest first, or only the unread ones.
  Future<NoticesSnapshot> fetchNotices({bool unreadOnly = false});

  /// Marks one notice as read on the server.
  Future<void> markRead(String id);

  /// Marks every notice as read on the server. Returns how many it changed.
  Future<int> markAllRead();
}

/// The repository the app uses.
///
/// It has no default on purpose: `main.dart` overrides it with the data
/// implementation, and a test overrides it with a fake. Reading it without an
/// override is a wiring mistake and fails at once.
@Riverpod(keepAlive: true)
NoticesRepository noticesRepository(Ref ref) {
  throw UnimplementedError(
    'noticesRepositoryProvider must be overridden in main.dart '
    '(or in a test) with a NoticesRepository implementation.',
  );
}
