import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_board/features/notices/data/notices_repository_impl.dart';
import 'package:notice_board/features/notices/domain/api_debug_controls.dart';
import 'package:notice_board/features/notices/presentation/widgets/notice_card.dart';

import '../../../helpers/mock_api_harness.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/screen_helpers.dart';

/// Four notices n_001..n_004, newest first on screen: Title 4, 3, 2, 1.
/// n_002 starts read, so three are unread.
MockApiHarness fourNotices() =>
    MockApiHarness(count: 4, readPositions: const <int>{1});

/// Starts the app on the real repository and the real mock API, with no
/// delay. A second call on the same [harness] is a restart: new providers and
/// a new mock, the same local storage.
Future<void> startApp(
  WidgetTester tester,
  MockApiHarness harness, {
  List<Override> overrides = const <Override>[],
}) {
  final repository = NoticesRepositoryImpl(
    harness.dioFor(harness.newAdapter()),
  );
  return pumpApp(tester, repository: repository, overrides: overrides);
}

Finder unreadBadge(String digit) => find.descendant(
  of: find.widgetWithText(FilterChip, 'Unread'),
  matching: find.text(digit),
);

/// The "New" label inside the card that shows [title].
Finder newLabelIn(String title) => find.descendant(
  of: find.ancestor(of: find.text(title), matching: find.byType(NoticeCard)),
  matching: find.text('New'),
);

void main() {
  group('after a restart', () {
    testWidgets('a notice that was opened is still read', (tester) async {
      usePhone(tester);
      final harness = fourNotices();
      await startApp(tester, harness);
      expect(unreadBadge('3'), findsOneWidget);

      await tester.tap(find.text('Title 1'));
      await tester.pumpAndSettle();
      expect(harness.store.saved, contains('n_001'), reason: 'saved locally');
      expect(unreadBadge('2'), findsOneWidget);

      await startApp(tester, harness); // restart

      expect(unreadBadge('2'), findsOneWidget);
      expect(newLabelIn('Title 1'), findsNothing);
      expect(newLabelIn('Title 3'), findsWidgets);
    });

    testWidgets('Mark all read is still done', (tester) async {
      usePhone(tester);
      final harness = fourNotices();
      await startApp(tester, harness);
      await tester.tap(find.widgetWithText(TextButton, 'Mark all read'));
      await tester.pumpAndSettle();
      expect(harness.store.saved, hasLength(4));

      await startApp(tester, harness); // restart

      expect(find.text('New'), findsNothing);
      expect(
        find.descendant(
          of: find.widgetWithText(FilterChip, 'Unread'),
          matching: find.byType(DecoratedBox),
        ),
        findsNothing,
        reason: 'no badge at zero',
      );
      await tester.tap(find.widgetWithText(FilterChip, 'Unread'));
      await tester.pumpAndSettle();
      expect(find.text("You're all caught up"), findsOneWidget);
    });

    testWidgets('a notice whose save failed is unread again', (tester) async {
      usePhone(tester);
      final harness = fourNotices();
      await startApp(tester, harness);
      harness.controls.failNextSave = true;

      await tester.tap(find.text('Title 1'));
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsOneWidget);
      expect(harness.store.saved, isNot(contains('n_001')));

      await startApp(tester, harness); // restart

      expect(unreadBadge('3'), findsOneWidget);
    });

    testWidgets('only what was saved comes back read, nothing extra', (
      tester,
    ) async {
      usePhone(tester);
      final harness = fourNotices();
      await startApp(tester, harness);
      await tester.tap(find.text('Title 4'));
      await tester.pumpAndSettle();

      await startApp(tester, harness); // restart

      expect(
        harness.store.saved,
        {'n_002', 'n_004'},
        reason:
            'what the seed had read, plus the one opened; not n_001 or n_003',
      );
      expect(unreadBadge('2'), findsOneWidget);
    });
  });

  group('the debug switch, through the panel', () {
    Future<void> switchOn(WidgetTester tester, String label) async {
      await tester.tap(find.byTooltip('Mock API controls'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      // Close the sheet by tapping the scrim above it.
      await tester.tapAt(const Offset(180, 40));
      await tester.pumpAndSettle();
    }

    List<Override> withControls(MockApiHarness harness) => <Override>[
      apiDebugControlsProvider.overrideWithValue(harness.controls),
    ];

    testWidgets('"Fail the next save" fails one save, and the next works', (
      tester,
    ) async {
      usePhone(tester);
      final harness = fourNotices();
      await startApp(tester, harness, overrides: withControls(harness));
      await switchOn(tester, 'Fail the next save');
      expect(harness.controls.failNextSave, isTrue);

      await tester.tap(find.text('Title 1'));
      await tester.pumpAndSettle();

      expect(harness.controls.failNextSave, isFalse, reason: 'fires once');
      expect(find.text("Couldn't mark as read"), findsOneWidget);
      expect(newLabelIn('Title 1'), findsOneWidget, reason: 'rolled back');
      expect(unreadBadge('3'), findsOneWidget);

      // Retry: the switch is off now, so the save goes through.
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsNothing);
      expect(newLabelIn('Title 1'), findsNothing);
      expect(unreadBadge('2'), findsOneWidget);
      expect(harness.store.saved, contains('n_001'));
    });

    testWidgets('it also fails a Mark all read once', (tester) async {
      usePhone(tester);
      final harness = fourNotices();
      await startApp(tester, harness, overrides: withControls(harness));
      await switchOn(tester, 'Fail the next save');

      await tester.tap(find.widgetWithText(TextButton, 'Mark all read'));
      await tester.pumpAndSettle();

      expect(find.text("Couldn't mark notices as read"), findsOneWidget);
      expect(find.text('New'), findsNWidgets(3), reason: 'all rolled back');
      expect(harness.store.saved, isEmpty);

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('New'), findsNothing);
      expect(harness.store.saved, hasLength(4));
    });

    testWidgets('"Fail the next load" fails one refresh, and the next works', (
      tester,
    ) async {
      usePhone(tester);
      final harness = fourNotices();
      await startApp(tester, harness, overrides: withControls(harness));
      await switchOn(tester, 'Fail the next load');

      await pullToRefresh(tester);
      await tester.pumpAndSettle();

      expect(find.text("Couldn't load notices"), findsOneWidget);
      expect(find.text('Title 1'), findsOneWidget, reason: 'list stays');
      expect(harness.controls.failNextLoad, isFalse);

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('"Empty the next load" shows the empty state on refresh', (
      tester,
    ) async {
      usePhone(tester);
      final harness = fourNotices();
      await startApp(tester, harness, overrides: withControls(harness));
      await switchOn(tester, 'Empty the next load');

      await pullToRefresh(tester);
      await tester.pumpAndSettle();

      expect(find.text('No notices yet'), findsOneWidget);
    });
  });

  group('a refresh with the real mock', () {
    testWidgets('keeps what the user marked read', (tester) async {
      usePhone(tester);
      final harness = fourNotices();
      await startApp(tester, harness);
      await tester.tap(find.text('Title 1'));
      await tester.pumpAndSettle();

      await pullToRefresh(tester);
      await tester.pumpAndSettle();

      expect(unreadBadge('2'), findsOneWidget);
      expect(newLabelIn('Title 1'), findsNothing);
    });
  });
}
