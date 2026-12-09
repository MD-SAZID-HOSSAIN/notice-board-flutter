import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/notice_fixtures.dart';
import '../../../helpers/screen_helpers.dart';

/// The "Couldn't mark as read" snackbar goes away in several ways: its Retry,
/// its close icon, another snackbar replacing it. The screen must stay quiet
/// and must not touch a snackbar that is not its own, whichever way it went.

Finder get closeIcon => find.descendant(
  of: find.byType(SnackBar),
  matching: find.byIcon(Icons.close),
);

/// Opens card [id] and lets its save fail, so the save snackbar is up.
Future<void> failSaveOf(
  WidgetTester tester,
  ScriptedNoticesRepository repository,
  String id,
) async {
  await tester.tap(card(id));
  await tester.pump();
  await endSave(tester, repository, repository.openSaves.single, ok: false);
}

void main() {
  group('after the save snackbar was closed by its X', () {
    testWidgets('opening the failed card again raises no error', (
      tester,
    ) async {
      usePhone(tester);
      final repository = await openScreen(tester);
      await failSaveOf(tester, repository, 'a');
      expect(inSnackBar(find.text("Couldn't mark as read")), findsOneWidget);

      await tester.tap(closeIcon);
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);

      // Close the card, then open it again: a new save starts and the failed
      // list empties while no snackbar is on screen.
      await tester.tap(card('a'));
      await tester.pumpAndSettle();
      await tester.tap(card('a'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(SnackBar), findsNothing);
      expect(repository.openSaves, hasLength(1), reason: 'the new save runs');
    });

    testWidgets('a later failure shows the snackbar again', (tester) async {
      usePhone(tester);
      final repository = await openScreen(tester);
      await failSaveOf(tester, repository, 'a');
      await tester.tap(closeIcon);
      await tester.pumpAndSettle();

      await failSaveOf(tester, repository, 'c');

      expect(tester.takeException(), isNull);
      // Two notices are failed now, so the wording is the plural one.
      expect(
        inSnackBar(find.text("Couldn't mark notices as read")),
        findsOneWidget,
      );
    });
  });

  group('after another snackbar replaced the save snackbar', () {
    testWidgets('recovering the failed notice leaves that snackbar alone', (
      tester,
    ) async {
      usePhone(tester);
      final repository = await openScreen(tester);
      await failSaveOf(tester, repository, 'a');

      // A failed pull to refresh puts its own snackbar in place of the save one.
      await pullToRefresh(tester);
      repository.fail();
      await tester.pumpAndSettle();
      expect(inSnackBar(find.text("Couldn't load notices")), findsOneWidget);
      expect(find.text("Couldn't mark as read"), findsNothing);

      // Opening the failed card again empties the failed list.
      await tester.tap(card('a'));
      await tester.pumpAndSettle();
      await tester.tap(card('a'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(
        inSnackBar(find.text("Couldn't load notices")),
        findsOneWidget,
        reason: 'the refresh snackbar is not the save snackbar to take away',
      );
    });
  });

  group('the save snackbar still goes away when it should', () {
    testWidgets('Retry that succeeds takes it away', (tester) async {
      usePhone(tester);
      final repository = await openScreen(tester);
      await failSaveOf(tester, repository, 'a');

      await tapRetry(tester);
      await endSave(tester, repository, repository.openSaves.single, ok: true);

      expect(tester.takeException(), isNull);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('reopening the failed card takes it away', (tester) async {
      usePhone(tester);
      final repository = await openScreen(tester);
      await failSaveOf(tester, repository, 'a');
      expect(find.byType(SnackBar), findsOneWidget);

      await tester.tap(card('a'));
      await tester.pumpAndSettle();
      await tester.tap(card('a'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(SnackBar), findsNothing);
    });
  });
}
