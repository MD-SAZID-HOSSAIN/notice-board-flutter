import 'package:notice_board/features/notices/domain/notices_repository.dart';
import 'package:notice_board/features/notices/domain/notices_snapshot.dart';

/// A stand-in repository for tests that do not care about the data: it always
/// has no notices and every save succeeds.
class FakeNoticesRepository implements NoticesRepository {
  const FakeNoticesRepository();

  @override
  Future<NoticesSnapshot> fetchNotices({bool unreadOnly = false}) async =>
      NoticesSnapshot(
        serverTime: DateTime(2026, 12, 9, 20, 30),
        notices: const [],
      );

  @override
  Future<void> markRead(String id) async {}

  @override
  Future<int> markAllRead() async => 0;
}
