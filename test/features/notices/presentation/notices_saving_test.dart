import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_board/features/notices/domain/notice.dart';
import 'package:notice_board/features/notices/presentation/widgets/notice_filter_chips.dart';

import '../../../helpers/notice_fixtures.dart';
import '../../../helpers/screen_helpers.dart';

void main() {
  group('opening a card marks it read', () {
    testWidgets('at once: the card turns read and the badge counts down', (
      tester,
    ) async {
      usePhone(tester);
      final repository = await openScreen(tester);
      expect(badgeText(tester), '2');
      expect(inCard('a', find.text('New')), findsOneWidget);

      await tester.tap(find.text('Title a'));
      await tester.pump(); // one frame, the save has not ended

      expect(repository.openSaves, hasLength(1), reason: 'save still running');
      expect(inCard('a', find.text('New')), findsNothing);
      expect(badgeText(tester), '1');
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('and keeps it read when the save succeeds', (tester) async {
      usePhone(tester);
      final repository = await openScreen(tester);
      await tester.tap(find.text('Title a'));
      await tester.pumpAndSettle();

      await endSave(tester, repository, repository.saves.single, ok: true);

      expect(inCard('a', find.text('New')), findsNothing);
      expect(badgeText(tester), '1');
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('closing the card sends nothing more', (tester) async {
      usePhone(tester);
      final repository = await openScreen(tester);
      await tester.tap(find.text('Title a'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Title a'));
      await tester.pumpAndSettle();

      expect(repository.saves, hasLength(1));
      expect(find.text('Body a'), findsNothing);
    });

    testWidgets('a read card sends nothing when opened', (tester) async {
      usePhone(tester);
      final repository = await openScreen(tester);

      await tester.tap(find.text('Title b'));
      await tester.pumpAndSettle();

      expect(repository.saves, isEmpty);
    });

    testWidgets('a quick double tap sends one save', (tester) async {
      usePhone(tester);
      final repository = await openScreen(tester);

      await tester.tap(find.text('Title a'));
      await tester.tap(find.text('Title a'));
      await tester.pumpAndSettle();

      expect(repository.saves, hasLength(1));
    });

    testWidgets('the badge disappears at zero', (tester) async {
      usePhone(tester);
      await openScreen(
        tester,
        notices: <Notice>[makeNotice('a'), makeNotice('b', isRead: true)],
      );
      expect(badgeText(tester), '1');

      await tester.tap(find.text('Title a'));
      await tester.pumpAndSettle();

      expect(badgeText(tester), isNull);
    });

    testWidgets('in Unread the open card stays until it is closed', (
      tester,
    ) async {
      usePhone(tester);
      await openScreen(tester);
      await tester.tap(find.widgetWithText(FilterChip, 'Unread'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Title a'));
      await tester.pumpAndSettle();
      expect(card('a'), findsOneWidget);
      expect(badgeText(tester), '1');

      await tester.tap(find.text('Title a'));
      await tester.pumpAndSettle();
      expect(card('a'), findsNothing);
    });
  });

  group('a failed save', () {
    testWidgets('takes the card back to unread and says so, kindly', (
      tester,
    ) async {
      usePhone(tester);
      final repository = await openScreen(tester);
      await tester.tap(find.text('Title a'));
      await tester.pumpAndSettle();

      await endSave(tester, repository, repository.saves.single, ok: false);

      expect(inCard('a', find.text('New')), findsOneWidget);
      expect(badgeText(tester), '2', reason: 'the badge goes back up');
      expect(find.byType(SnackBar), findsOneWidget);
      expect(inSnackBar(find.text("Couldn't mark as read")), findsOneWidget);
      expect(inSnackBar(find.text('Retry')), findsOneWidget);
    });

    testWidgets('shows no raw error text', (tester) async {
      usePhone(tester);
      final repository = await openScreen(tester);
      await tester.tap(find.text('Title a'));
      await tester.pumpAndSettle();

      await endSave(tester, repository, repository.saves.single, ok: false);

      expect(find.textContaining('Exception'), findsNothing);
      expect(find.textContaining('NoticesException'), findsNothing);
      expect(find.textContaining('500'), findsNothing);
      expect(find.textContaining('server'), findsNothing);
    });

    testWidgets('leaves the other cards alone', (tester) async {
      usePhone(tester);
      final repository = await openScreen(tester);
      await tester.tap(find.text('Title a'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Title c'));
      await tester.pumpAndSettle();

      await endSave(tester, repository, repository.saves[0], ok: false);

      expect(inCard('a', find.text('New')), findsOneWidget);
      expect(
        inCard('c', find.text('New')),
        findsNothing,
        reason: 'c is saving',
      );
      expect(badgeText(tester), '1');
    });

    testWidgets('the card can be opened again to try again', (tester) async {
      usePhone(tester);
      final repository = await openScreen(tester);
      await tester.tap(find.text('Title a'));
      await tester.pumpAndSettle();
      await endSave(tester, repository, repository.saves[0], ok: false);

      // The card is still open from before. Close it, then open it again.
      await tester.tap(find.text('Title a'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Title a'));
      await tester.pumpAndSettle();
      expect(repository.saves, hasLength(2));
      await endSave(tester, repository, repository.saves[1], ok: true);

      expect(inCard('a', find.text('New')), findsNothing);
      expect(find.byType(SnackBar), findsNothing, reason: 'nothing failed now');
    });
  });

  group('Mark all read', () {
    testWidgets('marks every card read and clears the badge at once', (
      tester,
    ) async {
      usePhone(tester);
      final repository = await openScreen(tester);
      expect(markAllEnabled(tester), isTrue);

      await tapMarkAll(tester);

      expect(find.text('New'), findsNothing);
      expect(badgeText(tester), isNull);
      expect(repository.openSaves, hasLength(1));
      expect(repository.saves.single.isBulk, isTrue);
    });

    testWidgets('is off while it runs and when nothing is unread', (
      tester,
    ) async {
      usePhone(tester);
      final repository = await openScreen(tester);

      await tapMarkAll(tester);

      expect(markAllEnabled(tester), isFalse);
      await endSave(tester, repository, repository.saves.single, ok: true);
      expect(markAllEnabled(tester), isFalse, reason: 'nothing left to mark');
    });

    testWidgets('is off from the start when everything is read', (
      tester,
    ) async {
      usePhone(tester);
      await openScreen(
        tester,
        notices: <Notice>[makeNotice('a', isRead: true)],
      );

      expect(markAllEnabled(tester), isFalse);
    });

    testWidgets('sends one request even if pressed twice', (tester) async {
      usePhone(tester);
      final repository = await openScreen(tester);

      await tester.tap(find.widgetWithText(TextButton, 'Mark all read'));
      await tester.tap(
        find.widgetWithText(TextButton, 'Mark all read'),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();

      expect(repository.saves, hasLength(1));
    });

    testWidgets('in Unread it leaves "You\'re all caught up"', (tester) async {
      usePhone(tester);
      await openScreen(tester);
      await tester.tap(find.widgetWithText(FilterChip, 'Unread'));
      await tester.pumpAndSettle();

      await tapMarkAll(tester);

      expect(find.text("You're all caught up"), findsOneWidget);
      expect(find.byType(NoticeFilterChips), findsOneWidget);
    });

    testWidgets('a failure brings the cards back, with wording for several', (
      tester,
    ) async {
      usePhone(tester);
      final repository = await openScreen(tester);
      await tapMarkAll(tester);

      await endSave(tester, repository, repository.saves.single, ok: false);

      expect(find.text('New'), findsNWidgets(2));
      expect(badgeText(tester), '2');
      expect(markAllEnabled(tester), isTrue);
      expect(
        inSnackBar(find.text("Couldn't mark notices as read")),
        findsOneWidget,
      );
      expect(inSnackBar(find.text('Retry')), findsOneWidget);
    });

    testWidgets('a failure does not undo a card that was saved on its own', (
      tester,
    ) async {
      usePhone(tester);
      final repository = await openScreen(tester);
      await tester.tap(find.text('Title a'));
      await tester.pumpAndSettle();
      await endSave(tester, repository, repository.saves[0], ok: true);

      await tapMarkAll(tester);
      await endSave(tester, repository, repository.saves[1], ok: false);

      expect(inCard('a', find.text('New')), findsNothing);
      expect(inCard('c', find.text('New')), findsOneWidget);
      expect(badgeText(tester), '1');
      // One notice is left, but a failed Mark all read always uses the wording
      // for several, because the request was for all of them.
      expect(
        inSnackBar(find.text("Couldn't mark notices as read")),
        findsOneWidget,
      );
    });
  });

  group('overlapping saves on the screen', () {
    testWidgets('a single that fails while Mark all read runs stays read', (
      tester,
    ) async {
      usePhone(tester);
      final repository = await openScreen(tester);
      await tester.tap(find.text('Title a'));
      await tester.pumpAndSettle();
      await tapMarkAll(tester);

      await endSave(tester, repository, repository.saves[0], ok: false);
      expect(inCard('a', find.text('New')), findsNothing);
      expect(find.byType(SnackBar), findsNothing);

      await endSave(tester, repository, repository.saves[1], ok: true);
      expect(find.text('New'), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('when both fail the card is unread and one snackbar shows', (
      tester,
    ) async {
      usePhone(tester);
      final repository = await openScreen(tester);
      await tester.tap(find.text('Title a'));
      await tester.pumpAndSettle();
      await tapMarkAll(tester);

      await endSave(tester, repository, repository.saves[0], ok: false);
      await endSave(tester, repository, repository.saves[1], ok: false);

      expect(find.text('New'), findsNWidgets(2));
      expect(find.byType(SnackBar), findsOneWidget);
    });

    testWidgets('a refresh during a save does not un-read the card', (
      tester,
    ) async {
      usePhone(tester);
      final repository = await openScreen(tester);
      await tester.tap(find.text('Title a'));
      await tester.pumpAndSettle();

      await pullToRefresh(tester);
      repository.answer(sample()); // a stale answer: a is unread
      await tester.pumpAndSettle();

      expect(inCard('a', find.text('New')), findsNothing);
      expect(badgeText(tester), '1');
    });
  });

  group('one snackbar, one Retry', () {
    testWidgets('two failed cards share one snackbar', (tester) async {
      usePhone(tester);
      final repository = await openScreen(tester);
      await tester.tap(find.text('Title a'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Title c'));
      await tester.pumpAndSettle();

      await endSave(tester, repository, repository.saves[0], ok: false);
      expect(inSnackBar(find.text("Couldn't mark as read")), findsOneWidget);
      await endSave(tester, repository, repository.saves[1], ok: false);

      expect(find.byType(SnackBar), findsOneWidget);
      expect(
        inSnackBar(find.text("Couldn't mark notices as read")),
        findsOneWidget,
      );
    });

    testWidgets('Retry after single failures saves each card, not everything', (
      tester,
    ) async {
      usePhone(tester);
      final repository = await openScreen(tester);
      await tester.tap(find.text('Title a'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Title c'));
      await tester.pumpAndSettle();
      await endSave(tester, repository, repository.saves[0], ok: false);
      await endSave(tester, repository, repository.saves[1], ok: false);

      await tapRetry(tester);

      final retries = repository.saves.skip(2).toList();
      expect(retries.map((s) => s.id), ['a', 'c']);
      expect(retries.any((s) => s.isBulk), isFalse);
      expect(find.text('New'), findsNothing, reason: 'read again at once');
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('Retry after Mark all read failed sends one Mark all read', (
      tester,
    ) async {
      usePhone(tester);
      final repository = await openScreen(tester);
      await tapMarkAll(tester);
      await endSave(tester, repository, repository.saves[0], ok: false);

      await tapRetry(tester);

      expect(repository.saves, hasLength(2));
      expect(repository.saves.last.isBulk, isTrue);
      expect(find.text('New'), findsNothing);
      await endSave(tester, repository, repository.saves[1], ok: true);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('Retry that partly fails keeps one snackbar for the rest', (
      tester,
    ) async {
      usePhone(tester);
      final repository = await openScreen(tester);
      await tester.tap(find.text('Title a'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Title c'));
      await tester.pumpAndSettle();
      await endSave(tester, repository, repository.saves[0], ok: false);
      await endSave(tester, repository, repository.saves[1], ok: false);
      await tapRetry(tester);

      await endSave(tester, repository, repository.saves[2], ok: true);
      await endSave(tester, repository, repository.saves[3], ok: false);

      expect(inCard('a', find.text('New')), findsNothing);
      expect(inCard('c', find.text('New')), findsOneWidget);
      expect(find.byType(SnackBar), findsOneWidget);
      expect(inSnackBar(find.text("Couldn't mark as read")), findsOneWidget);
    });

    testWidgets('the snackbar stays until it is dealt with', (tester) async {
      usePhone(tester);
      final repository = await openScreen(tester);
      await tester.tap(find.text('Title a'));
      await tester.pumpAndSettle();
      await endSave(tester, repository, repository.saves.single, ok: false);

      await tester.pump(const Duration(minutes: 5));

      expect(find.byType(SnackBar), findsOneWidget);
    });

    testWidgets('closing it keeps the card unread and loses nothing', (
      tester,
    ) async {
      usePhone(tester);
      final repository = await openScreen(tester);
      await tester.tap(find.text('Title a'));
      await tester.pumpAndSettle();
      await endSave(tester, repository, repository.saves.single, ok: false);

      await tester.tap(inSnackBar(find.byIcon(Icons.close)));
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsNothing);
      expect(inCard('a', find.text('New')), findsOneWidget);
      expect(badgeText(tester), '2');
    });

    testWidgets('it goes away by itself when a retry by tapping succeeds', (
      tester,
    ) async {
      usePhone(tester);
      final repository = await openScreen(tester);
      await tester.tap(find.text('Title a'));
      await tester.pumpAndSettle();
      await endSave(tester, repository, repository.saves[0], ok: false);
      expect(find.byType(SnackBar), findsOneWidget);

      await tester.tap(find.text('Title a')); // close
      await tester.pumpAndSettle();
      await tester.tap(find.text('Title a')); // open: tries again
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsNothing, reason: 'nothing failed now');
    });

    testWidgets('the same failed list does not make a second snackbar', (
      tester,
    ) async {
      usePhone(tester);
      final repository = await openScreen(tester);
      await tester.tap(find.text('Title a'));
      await tester.pumpAndSettle();
      await endSave(tester, repository, repository.saves[0], ok: false);

      await pullToRefresh(tester);
      repository.answer(sample());
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsOneWidget);
    });
  });

  group('English and Bangla', () {
    testWidgets('the failure messages are in Bangla', (tester) async {
      usePhone(tester);
      final repository = await openScreen(tester, locale: const Locale('bn'));
      await tester.tap(find.text('শিরোনাম a'));
      await tester.pumpAndSettle();
      await endSave(tester, repository, repository.saves[0], ok: false);

      expect(
        inSnackBar(find.text('পঠিত হিসেবে চিহ্নিত করা যায়নি')),
        findsOneWidget,
      );
      expect(inSnackBar(find.text('আবার চেষ্টা করুন')), findsOneWidget);

      await tester.tap(find.text('শিরোনাম c'));
      await tester.pumpAndSettle();
      await endSave(tester, repository, repository.saves[1], ok: false);

      expect(
        inSnackBar(find.text('নোটিশগুলো পঠিত হিসেবে চিহ্নিত করা যায়নি')),
        findsOneWidget,
      );
    });

    testWidgets('the Bangla badge counts down in Bangla digits', (
      tester,
    ) async {
      usePhone(tester);
      await openScreen(tester, locale: const Locale('bn'));
      await tester.tap(find.text('শিরোনাম a'));
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.widgetWithText(FilterChip, 'অপঠিত'),
          matching: find.text('১'),
        ),
        findsOneWidget,
      );
    });
  });

  group('large text and screen readers', () {
    for (final scale in <double>[2, 3]) {
      testWidgets('the failure snackbar and cards fit at ${scale}x text', (
        tester,
      ) async {
        usePhone(tester, textScale: scale);
        final repository = await openScreen(tester);
        await scrollAndTap(tester, find.text('Title a'));
        await scrollAndTap(tester, find.text('Title c'));
        await endSave(tester, repository, repository.saves[0], ok: false);
        await endSave(tester, repository, repository.saves[1], ok: false);

        expect(tester.takeException(), isNull);
        expect(find.byType(SnackBar), findsOneWidget);
      });
    }

    testWidgets('a card says "Read" to a screen reader after it is opened', (
      tester,
    ) async {
      usePhone(tester);
      final handle = tester.ensureSemantics();
      await openScreen(tester);
      expect(
        find.bySemanticsLabel('Title a. Unread. Today, 14:05 · Exams'),
        findsOneWidget,
      );

      await tester.tap(find.text('Title a'));
      await tester.pumpAndSettle();

      expect(
        find.bySemanticsLabel('Title a. Read. Today, 14:05 · Exams'),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('the snackbar action is a labelled button of 48 dp', (
      tester,
    ) async {
      usePhone(tester);
      final handle = tester.ensureSemantics();
      final repository = await openScreen(tester);
      await tester.tap(find.text('Title a'));
      await tester.pumpAndSettle();
      await endSave(tester, repository, repository.saves[0], ok: false);

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });
  });
}
