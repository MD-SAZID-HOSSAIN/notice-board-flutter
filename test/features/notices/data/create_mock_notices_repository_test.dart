import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/features/notices/data/create_mock_notices_repository.dart';
import 'package:notice_board/features/notices/data/mock/mock_api_config.dart';
import 'package:notice_board/features/notices/domain/notices_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// These tests use the real asset bundle and `shared_preferences` (its test
/// double). Only the delay and the clock are swapped, so nothing really waits.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const instant = MockApiConfig(
    loadDelay: Duration.zero,
    saveDelay: Duration.zero,
  );

  Future<NoticesRepository> build() => createMockNoticesRepository(
    config: instant,
    isOnline: () async => true,
    clock: () => DateTime(2026, 12, 9, 20, 30),
  );

  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  test(
    'the seed is bundled and served, newest first, nothing from the future',
    () async {
      final snapshot = await (await build()).fetchNotices();

      expect(
        snapshot.notices.map((n) => n.id),
        containsAll(<String>['n_001', 'n_002', 'n_003', 'n_004', 'n_005']),
      );
      for (var i = 1; i < snapshot.notices.length; i++) {
        expect(
          snapshot.notices[i - 1].publishedAt.isBefore(
            snapshot.notices[i].publishedAt,
          ),
          isFalse,
          reason: 'position $i is newer than position ${i - 1}',
        );
      }
      expect(
        snapshot.notices.every(
          (n) => !n.publishedAt.isAfter(snapshot.serverTime),
        ),
        isTrue,
      );
    },
  );

  test('the brief records start with the brief read flags', () async {
    final snapshot = await (await build()).fetchNotices();

    bool isRead(String id) =>
        snapshot.notices.singleWhere((n) => n.id == id).isRead;
    expect(isRead('n_001'), isFalse);
    expect(isRead('n_002'), isTrue);
    expect(isRead('n_003'), isFalse);
    expect(isRead('n_004'), isTrue);
    expect(isRead('n_005'), isTrue);
  });

  test(
    'a notice read in one run is still read in the next (shared_preferences)',
    () async {
      await (await build()).markRead('n_001');

      final nextRun = await (await build()).fetchNotices();

      expect(
        nextRun.notices.singleWhere((n) => n.id == 'n_001').isRead,
        isTrue,
      );
    },
  );

  test(
    'saved flags from an earlier run are used on the very first fetch',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'read_notice_ids': <String>['n_003'],
      });

      final snapshot = await (await build()).fetchNotices();

      expect(
        snapshot.notices.singleWhere((n) => n.id == 'n_003').isRead,
        isTrue,
      );
    },
  );
}
