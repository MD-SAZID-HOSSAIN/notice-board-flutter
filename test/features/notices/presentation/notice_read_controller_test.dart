import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/app/provider_config.dart';
import 'package:notice_board/features/notices/domain/notice.dart';
import 'package:notice_board/features/notices/domain/notice_filter.dart';
import 'package:notice_board/features/notices/domain/notices_repository.dart';
import 'package:notice_board/features/notices/presentation/notice_read_controller.dart';
import 'package:notice_board/features/notices/presentation/notices_controller.dart';

import '../../../helpers/notice_fixtures.dart';

/// a and c are unread, b is read.
List<Notice> threeNotices() => <Notice>[
  makeNotice('a'),
  makeNotice('b', isRead: true),
  makeNotice('c'),
];

void main() {
  late ScriptedNoticesRepository repository;
  late ProviderContainer container;

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  setUp(() async {
    repository = ScriptedNoticesRepository();
    container = ProviderContainer(
      retry: noRetry,
      overrides: [noticesRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    // Listen, as the screen does, so the providers stay built.
    container.listen(displayedNoticesProvider, (_, _) {});
    container.listen(noticeReadControllerProvider, (_, _) {});

    repository.answer(threeNotices());
    await container.read(noticesControllerProvider.future);
  });

  NoticeReadController controller() =>
      container.read(noticeReadControllerProvider.notifier);

  List<Notice> shown() => container.read(displayedNoticesProvider)!.notices;

  bool isRead(String id) => shown().firstWhere((n) => n.id == id).isRead;

  int unread() => unreadCount(shown());

  List<String> failedIds() =>
      container.read(noticeReadControllerProvider).failed.toList();

  /// Ends a save and lets the controller see it.
  Future<void> end(SaveCall call, {required bool ok}) async {
    ok ? repository.succeedSave(call) : repository.failSave(call);
    await settle();
  }

  group('opening a notice', () {
    test('marks it read at once, before the save ends', () {
      expect(unread(), 2);

      controller().markOpened('a');

      expect(isRead('a'), isTrue);
      expect(unread(), 1, reason: 'the badge counts down in the same frame');
      expect(repository.saves, hasLength(1));
      expect(repository.saves.single.id, 'a');
      expect(repository.saves.single.isOpen, isTrue);
    });

    test('keeps it read when the save succeeds', () async {
      controller().markOpened('a');
      await end(repository.saves.single, ok: true);

      expect(isRead('a'), isTrue);
      expect(unread(), 1);
      expect(failedIds(), isEmpty);
    });

    test('takes it back when the save fails, and lists it', () async {
      controller().markOpened('a');
      await end(repository.saves.single, ok: false);

      expect(isRead('a'), isFalse);
      expect(unread(), 2, reason: 'the badge goes back up');
      expect(failedIds(), ['a']);
    });

    test('a failure never changes another notice', () async {
      controller().markOpened('a');
      await end(repository.saves.single, ok: false);

      expect(isRead('b'), isTrue);
      expect(isRead('c'), isFalse);
    });

    test('a notice that is already read sends nothing', () {
      controller().markOpened('b');

      expect(repository.saves, isEmpty);
    });

    test('an unknown id sends nothing', () {
      controller().markOpened('zzz');

      expect(repository.saves, isEmpty);
    });
  });

  group('double tap', () {
    test('a second tap while the save runs sends nothing', () {
      controller().markOpened('a');
      controller().markOpened('a');
      controller().markOpened('a');

      expect(repository.saves, hasLength(1));
    });

    test('a tap after the save succeeded sends nothing', () async {
      controller().markOpened('a');
      await end(repository.saves.single, ok: true);

      controller().markOpened('a');

      expect(repository.saves, hasLength(1));
    });

    test('a tap after the save failed tries again', () async {
      controller().markOpened('a');
      await end(repository.saves.single, ok: false);

      controller().markOpened('a');

      expect(repository.saves, hasLength(2));
      expect(isRead('a'), isTrue, reason: 'read again, at once');
      expect(failedIds(), isEmpty, reason: 'it is being saved again');
    });

    test('two different notices save independently', () async {
      controller().markOpened('a');
      controller().markOpened('c');

      expect(repository.saves.map((s) => s.id), ['a', 'c']);
      await end(repository.saves[0], ok: false);
      expect(isRead('a'), isFalse);
      expect(isRead('c'), isTrue, reason: 'c is still being saved');
    });
  });

  group('Mark all read', () {
    test('marks every unread notice read at once, with one request', () {
      controller().markAllRead();

      expect(unread(), 0);
      expect(repository.saves, hasLength(1));
      expect(repository.saves.single.isBulk, isTrue);
    });

    test('keeps them read when the save succeeds', () async {
      controller().markAllRead();
      await end(repository.saves.single, ok: true);

      expect(unread(), 0);
      expect(failedIds(), isEmpty);
    });

    test('takes back the notices it changed when it fails', () async {
      controller().markAllRead();
      await end(repository.saves.single, ok: false);

      expect(unread(), 2);
      expect(isRead('a'), isFalse);
      expect(isRead('c'), isFalse);
      expect(isRead('b'), isTrue, reason: 'b was read before; it stays read');
      expect(failedIds(), ['a', 'c']);
    });

    test(
      'a failure does not undo a notice that was saved on its own',
      () async {
        controller().markOpened('a');
        await end(repository.saves.single, ok: true);

        controller().markAllRead();
        await end(repository.saves.last, ok: false);

        expect(isRead('a'), isTrue, reason: 'its own save succeeded');
        expect(isRead('c'), isFalse);
        expect(failedIds(), ['c']);
      },
    );

    test('a second press while it runs sends nothing', () {
      controller().markAllRead();
      controller().markAllRead();

      expect(repository.saves, hasLength(1));
      expect(container.read(noticeReadControllerProvider).bulkInFlight, isTrue);
    });

    test('with nothing unread it sends nothing', () async {
      controller().markAllRead();
      await end(repository.saves.single, ok: true);

      controller().markAllRead();

      expect(repository.saves, hasLength(1));
    });

    test('can run again after a failure', () async {
      controller().markAllRead();
      await end(repository.saves.single, ok: false);

      controller().markAllRead();

      expect(repository.saves, hasLength(2));
      expect(unread(), 0);
    });
  });

  group('overlapping a single save and Mark all read', () {
    test(
      'the single save fails first: the notice stays read until the bulk ends',
      () async {
        controller().markOpened('a');
        controller().markAllRead();
        final single = repository.saves[0];
        final bulk = repository.saves[1];

        await end(single, ok: false);
        expect(isRead('a'), isTrue, reason: 'the bulk save still covers it');
        expect(failedIds(), isEmpty);

        await end(bulk, ok: true);
        expect(isRead('a'), isTrue);
        expect(failedIds(), isEmpty);
      },
    );

    test('both fail: the notice goes back to unread', () async {
      controller().markOpened('a');
      controller().markAllRead();

      await end(repository.saves[0], ok: false);
      await end(repository.saves[1], ok: false);

      expect(isRead('a'), isFalse);
      expect(failedIds(), containsAll(<String>['a', 'c']));
    });

    test(
      'the bulk fails, the single succeeds: the notice stays read',
      () async {
        controller().markOpened('a');
        controller().markAllRead();

        await end(repository.saves[1], ok: false);
        expect(isRead('a'), isTrue, reason: 'its own save is still running');
        await end(repository.saves[0], ok: true);

        expect(isRead('a'), isTrue);
        expect(isRead('c'), isFalse);
        expect(failedIds(), ['c']);
      },
    );

    test(
      'opening a card a running bulk covers still sends its own save (D-12)',
      () async {
        controller().markAllRead();

        controller().markOpened('a');

        expect(repository.saves, hasLength(2));
        await end(repository.saves[0], ok: false);
        await end(repository.saves[1], ok: true);
        expect(isRead('a'), isTrue);
        expect(isRead('c'), isFalse, reason: 'only the bulk covered c');
      },
    );
  });

  group('Retry', () {
    Future<void> failTwoSingles() async {
      controller().markOpened('a');
      controller().markOpened('c');
      await end(repository.saves[0], ok: false);
      await end(repository.saves[1], ok: false);
    }

    test(
      'after single failures sends one save per notice and no Mark all read',
      () async {
        await failTwoSingles();
        expect(failedIds(), ['a', 'c']);

        controller().retry();

        final retries = repository.saves.skip(2).toList();
        expect(retries.map((s) => s.id), ['a', 'c']);
        expect(retries.every((s) => !s.isBulk), isTrue);
        expect(unread(), 0, reason: 'read again at once');
        expect(failedIds(), isEmpty);
      },
    );

    test('changes the failed list once, from some to none', () async {
      await failTwoSingles();
      final seen = <Set<String>>[];
      container.listen(noticeReadControllerProvider, (_, next) {
        seen.add(next.failed);
      });

      controller().retry();

      // No half-way step with one notice left: the screen would flicker its
      // snackbar between "several" and "one".
      expect(seen, hasLength(1));
      expect(seen.single, isEmpty);
    });

    test('after a bulk failure sends exactly one Mark all read', () async {
      controller().markAllRead();
      await end(repository.saves.single, ok: false);

      controller().retry();

      expect(repository.saves, hasLength(2));
      expect(repository.saves.last.isBulk, isTrue);
      expect(unread(), 0);
    });

    test('one Retry covers failures of both kinds', () async {
      controller().markAllRead();
      await end(repository.saves[0], ok: false);
      controller().markOpened('a');
      await end(repository.saves[1], ok: false);
      expect(failedIds(), containsAll(<String>['a', 'c']));

      controller().retry();

      expect(repository.saves, hasLength(3));
      expect(repository.saves.last.isBulk, isTrue);
    });

    test('a second press while the retry runs does nothing', () async {
      await failTwoSingles();

      controller().retry();
      controller().retry();

      expect(repository.saves, hasLength(4));
    });

    test('a partial failure leaves only the rest failed', () async {
      await failTwoSingles();
      controller().retry();

      await end(repository.saves[2], ok: true);
      await end(repository.saves[3], ok: false);

      expect(isRead('a'), isTrue);
      expect(isRead('c'), isFalse);
      expect(failedIds(), ['c']);
    });

    test('everything saved: nothing is left failed', () async {
      await failTwoSingles();
      controller().retry();

      await end(repository.saves[2], ok: true);
      await end(repository.saves[3], ok: true);

      expect(failedIds(), isEmpty);
      expect(container.read(noticeReadControllerProvider).retryPlan, isNull);
    });

    test('with nothing failed it does nothing', () {
      controller().retry();

      expect(repository.saves, isEmpty);
    });
  });

  group('a refresh while saving', () {
    Future<void> refreshWith(List<Notice> notices) async {
      final running = container
          .read(noticesControllerProvider.notifier)
          .refresh();
      await settle();
      repository.answer(notices);
      await running;
    }

    test(
      'a stale answer cannot un-read a notice that is being saved',
      () async {
        controller().markOpened('a');

        await refreshWith(threeNotices()); // still says a is unread

        expect(isRead('a'), isTrue);
      },
    );

    test('a stale answer cannot un-read a notice that was confirmed', () async {
      controller().markOpened('a');
      await end(repository.saves.single, ok: true);

      await refreshWith(threeNotices());

      expect(isRead('a'), isTrue);
    });

    test('a failure after a refresh still rolls back', () async {
      controller().markOpened('a');
      await refreshWith(threeNotices());

      await end(repository.saves.single, ok: false);

      expect(isRead('a'), isFalse);
      expect(failedIds(), ['a']);
    });

    test('a refresh that says a failed notice is read clears it', () async {
      controller().markOpened('a');
      await end(repository.saves.single, ok: false);
      expect(failedIds(), ['a']);

      await refreshWith(<Notice>[
        makeNotice('a', isRead: true),
        makeNotice('b', isRead: true),
        makeNotice('c'),
      ]);

      expect(failedIds(), isEmpty);
      expect(isRead('a'), isTrue);
    });

    test(
      'a new unread notice arriving while a bulk runs waits for the next one',
      () async {
        controller().markAllRead();
        await refreshWith(<Notice>[...threeNotices(), makeNotice('d')]);
        expect(isRead('d'), isFalse, reason: 'the bulk did not cover it');

        controller().markAllRead(); // blocked while the first runs
        expect(repository.saves, hasLength(1));

        await end(repository.saves.single, ok: true);
        controller().markAllRead();
        expect(repository.saves, hasLength(2));
        expect(isRead('d'), isTrue);
      },
    );

    test('the list and the badge follow a refresh that adds notices', () async {
      await refreshWith(<Notice>[...threeNotices(), makeNotice('d')]);

      expect(unread(), 3);
    });
  });

  group('no raw errors', () {
    test('any error from a save is only a failed notice', () async {
      controller().markOpened('a');
      repository.saves.single.done.completeError(StateError('raw text'));
      await settle();

      expect(isRead('a'), isFalse);
      expect(failedIds(), ['a']);
      // The error did not escape into the provider state or the zone.
      expect(container.read(noticeReadControllerProvider).failed, isNotEmpty);
    });

    test('the notices list is not touched by a failed save', () async {
      controller().markOpened('a');
      await end(repository.saves.single, ok: false);

      expect(container.read(noticesControllerProvider).hasError, isFalse);
      expect(shown(), hasLength(3));
    });
  });
}
