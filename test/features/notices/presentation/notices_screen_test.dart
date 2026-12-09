import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_board/app/theme/app_colors.dart';
import 'package:notice_board/features/notices/data/mock/mock_api_controls.dart';
import 'package:notice_board/features/notices/domain/api_debug_controls.dart';
import 'package:notice_board/features/notices/domain/notice.dart';
import 'package:notice_board/features/notices/domain/notices_exception.dart';
import 'package:notice_board/features/notices/presentation/widgets/notice_card.dart';
import 'package:notice_board/features/notices/presentation/widgets/notice_filter_chips.dart';
import 'package:notice_board/features/notices/presentation/widgets/notices_states.dart';

import '../../../helpers/notice_fixtures.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/screen_helpers.dart';

/// What a screen reader says for the Unread chip: its word, then the badge's
/// own sentence. The bare digit inside the badge is hidden, so it is not read
/// twice.
String _unreadChipLabel(WidgetTester tester) {
  final chip = find.byType(FilterChip).at(1);
  return tester.getSemantics(chip).label.replaceAll('\n', ' ');
}

void main() {
  group('loading', () {
    testWidgets('shows five skeleton rows and the header, nothing else', (
      tester,
    ) async {
      usePhone(tester);
      final repository = ScriptedNoticesRepository();
      await pumpApp(tester, repository: repository);

      expect(find.byType(NoticesSkeleton), findsOneWidget);
      expect(find.text('Notices'), findsOneWidget);
      expect(find.byType(NoticeFilterChips), findsNothing);
      expect(find.byType(NoticeCard), findsNothing);
      expect(find.text('No notices yet'), findsNothing);
      expect(find.text("Couldn't load notices"), findsNothing);
      // Each skeleton row is a decorated box with a 44-wide tile block.
      final tiles = find.descendant(
        of: find.byType(NoticesSkeleton),
        matching: find.byWidgetPredicate(
          (w) => w is Container && w.constraints?.maxWidth == 44,
        ),
      );
      expect(tiles, findsNWidgets(5));
    });

    testWidgets('tells a screen reader that notices are loading', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpApp(tester, repository: ScriptedNoticesRepository());

      expect(find.bySemanticsLabel('Loading notices'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('the skeleton gives way to the list when the load ends', (
      tester,
    ) async {
      final repository = ScriptedNoticesRepository();
      await pumpApp(tester, repository: repository);
      expect(find.byType(NoticesSkeleton), findsOneWidget);

      repository.answer(sample());
      await tester.pumpAndSettle();

      expect(find.byType(NoticesSkeleton), findsNothing);
      expect(find.byType(NoticeCard), findsNWidgets(4));
    });
  });

  group('the list', () {
    testWidgets('shows the notices in the order given', (tester) async {
      usePhone(tester);
      await openScreen(tester);

      final titles = tester
          .widgetList<NoticeCard>(find.byType(NoticeCard))
          .map((c) => c.notice.id)
          .toList();
      expect(titles, <String>['a', 'b', 'c', 'd']);
      expect(find.text('Title a'), findsOneWidget);
    });

    testWidgets('each card shows icon, title, relative time and category', (
      tester,
    ) async {
      usePhone(tester);
      await openScreen(tester);

      expect(inCard('a', find.text('Title a')), findsOneWidget);
      expect(inCard('a', find.text('Today, 14:05 · Exams')), findsOneWidget);
      expect(inCard('a', find.byIcon(Icons.campaign_outlined)), findsOneWidget);
      expect(
        inCard('b', find.text('Yesterday, 09:30 · Classes')),
        findsOneWidget,
      );
      expect(inCard('b', find.byIcon(Icons.videocam_outlined)), findsOneWidget);
      expect(inCard('c', find.text('Dec 7, 09:00 · General')), findsOneWidget);
      expect(
        inCard('c', find.byIcon(Icons.description_outlined)),
        findsOneWidget,
      );
    });

    testWidgets('unread cards say "New" in text, read cards do not', (
      tester,
    ) async {
      usePhone(tester);
      await openScreen(tester);

      expect(find.text('New'), findsNWidgets(2));
      expect(inCard('a', find.text('New')), findsOneWidget);
      expect(inCard('c', find.text('New')), findsOneWidget);
      expect(inCard('b', find.text('New')), findsNothing);
      expect(inCard('d', find.text('New')), findsNothing);
    });

    testWidgets('unread titles are bolder than read titles (not only tinted)', (
      tester,
    ) async {
      usePhone(tester);
      await openScreen(tester);

      FontWeight? weightOf(String id) => tester
          .widget<Text>(inCard(id, find.text('Title $id')))
          .style
          ?.fontWeight;

      expect(weightOf('a'), FontWeight.w700);
      expect(weightOf('b'), FontWeight.w400);
    });

    testWidgets('read cards use a quieter surface but stay readable', (
      tester,
    ) async {
      usePhone(tester);
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await openScreen(tester);

      Color? surfaceOf(String id) => tester
          .widget<Material>(inCard(id, find.byType(Material)).first)
          .color;

      expect(surfaceOf('a'), AppColors.light.primaryContainer);
      expect(surfaceOf('b'), AppColors.light.surfaceContainer);
      // Readable: the read title uses a text colour, not a faded opacity.
      final title = tester.widget<Text>(inCard('b', find.text('Title b')));
      expect(title.style?.color, AppColors.light.onSurfaceVariant);
      expect(find.byType(Opacity), findsNothing);
    });

    testWidgets('has a Mark all read button, on while something is unread', (
      tester,
    ) async {
      usePhone(tester);
      await openScreen(tester);

      final button = tester.widget<TextButton>(
        find.widgetWithText(TextButton, 'Mark all read'),
      );
      expect(button.onPressed, isNotNull);
    });
  });

  group('the chips and the unread badge', () {
    testWidgets('start on All, and the Unread chip shows the count', (
      tester,
    ) async {
      usePhone(tester);
      await openScreen(tester);

      FilterChip chip(String label) =>
          tester.widget<FilterChip>(find.widgetWithText(FilterChip, label));
      expect(chip('All').selected, isTrue);
      expect(chip('Unread').selected, isFalse);
      expect(
        find.descendant(
          of: find.widgetWithText(FilterChip, 'Unread'),
          matching: find.text('2'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.widgetWithText(FilterChip, 'All'),
          matching: find.text('2'),
        ),
        findsNothing,
      );
    });

    testWidgets('the badge is hidden at zero', (tester) async {
      usePhone(tester);
      await openScreen(
        tester,
        notices: <Notice>[makeNotice('a', isRead: true)],
      );

      expect(find.text('0'), findsNothing);
      expect(
        tester
            .widget<FilterChip>(find.widgetWithText(FilterChip, 'Unread'))
            .selected,
        isFalse,
      );
    });

    testWidgets('Unread shows only the unread notices', (tester) async {
      usePhone(tester);
      await openScreen(tester);

      await tester.tap(find.widgetWithText(FilterChip, 'Unread'));
      await tester.pumpAndSettle();

      expect(find.byType(NoticeCard), findsNWidgets(2));
      expect(card('a'), findsOneWidget);
      expect(card('c'), findsOneWidget);
      expect(card('b'), findsNothing);
      expect(
        tester
            .widget<FilterChip>(find.widgetWithText(FilterChip, 'Unread'))
            .selected,
        isTrue,
      );
    });

    testWidgets('All brings every notice back', (tester) async {
      usePhone(tester);
      await openScreen(tester);

      await tester.tap(find.widgetWithText(FilterChip, 'Unread'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilterChip, 'All'));
      await tester.pumpAndSettle();

      expect(find.byType(NoticeCard), findsNWidgets(4));
    });

    testWidgets('tapping the selected chip keeps it selected', (tester) async {
      usePhone(tester);
      await openScreen(tester);

      await tester.tap(find.widgetWithText(FilterChip, 'All'));
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<FilterChip>(find.widgetWithText(FilterChip, 'All'))
            .selected,
        isTrue,
      );
    });
  });

  group('opening a card in place', () {
    testWidgets('a tap shows the full text, a second tap hides it', (
      tester,
    ) async {
      usePhone(tester);
      await openScreen(tester);
      expect(find.text('Body a'), findsNothing);

      await tester.tap(find.text('Title a'));
      await tester.pumpAndSettle();
      expect(inCard('a', find.text('Body a')), findsOneWidget);
      expect(find.byType(Navigator), findsOneWidget, reason: 'still one page');

      await tester.tap(find.text('Title a'));
      await tester.pumpAndSettle();
      expect(find.text('Body a'), findsNothing);
    });

    testWidgets('opening another card closes the first', (tester) async {
      usePhone(tester);
      await openScreen(tester);

      await tester.tap(find.text('Title a'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Title c'));
      await tester.pumpAndSettle();

      expect(find.text('Body a'), findsNothing);
      expect(find.text('Body c'), findsOneWidget);
    });

    testWidgets('changing the filter closes the open card', (tester) async {
      usePhone(tester);
      await openScreen(tester);
      await tester.tap(find.text('Title a'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilterChip, 'Unread'));
      await tester.pumpAndSettle();

      expect(find.text('Body a'), findsNothing);
    });

    testWidgets(
      'an open card stays in Unread after it turns read, until closed',
      (tester) async {
        usePhone(tester);
        await openScreen(tester);
        await tester.tap(find.widgetWithText(FilterChip, 'Unread'));
        await tester.pumpAndSettle();

        // Opening marks it read at once, but it must not vanish under the thumb.
        await tester.tap(find.text('Title a'));
        await tester.pumpAndSettle();

        expect(card('a'), findsOneWidget, reason: 'still open, so still shown');
        expect(inCard('a', find.text('Body a')), findsOneWidget);
        expect(inCard('a', find.text('New')), findsNothing, reason: 'read now');
        expect(card('c'), findsOneWidget);

        await tester.tap(find.text('Title a'));
        await tester.pumpAndSettle();

        expect(card('a'), findsNothing, reason: 'closed, so it leaves Unread');
        expect(card('c'), findsOneWidget);
      },
    );

    testWidgets('it also stays when a refresh says it is read', (tester) async {
      usePhone(tester);
      final repository = await openScreen(tester);
      await tester.tap(find.widgetWithText(FilterChip, 'Unread'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Title a'));
      await tester.pumpAndSettle();

      await pullToRefresh(tester);
      repository.answer(<Notice>[
        makeNotice('a', category: NoticeCategory.exams, isRead: true),
        ...sample().skip(1),
      ]);
      await tester.pumpAndSettle();

      expect(card('a'), findsOneWidget);
      expect(inCard('a', find.text('Body a')), findsOneWidget);
    });
  });

  group('the empty views', () {
    testWidgets('no notices at all shows the empty state', (tester) async {
      usePhone(tester);
      await openScreen(tester, notices: const <Notice>[]);

      expect(find.text('No notices yet'), findsOneWidget);
      expect(
        find.text('New notices from your school show up here'),
        findsOneWidget,
      );
      expect(find.byType(NoticeFilterChips), findsNothing);
      expect(find.text('Notices'), findsOneWidget);
    });

    testWidgets('the empty state can be pulled to refresh', (tester) async {
      usePhone(tester);
      final repository = await openScreen(tester, notices: const <Notice>[]);

      await pullToRefresh(tester);
      expect(repository.fetchCount, 2);
      repository.answer(sample());
      await tester.pumpAndSettle();

      expect(find.byType(NoticeCard), findsNWidgets(4));
    });

    testWidgets('Unread with nothing unread says "You\'re all caught up"', (
      tester,
    ) async {
      usePhone(tester);
      await openScreen(
        tester,
        notices: <Notice>[
          makeNotice('a', isRead: true),
          makeNotice('b', isRead: true),
        ],
      );

      await tester.tap(find.widgetWithText(FilterChip, 'Unread'));
      await tester.pumpAndSettle();

      expect(find.text("You're all caught up"), findsOneWidget);
      expect(find.text('You have no unread notices.'), findsOneWidget);
      expect(find.byType(NoticeCard), findsNothing);
      expect(find.text('No notices yet'), findsNothing);
      // The chips stay, so the user can go back (D-22).
      expect(find.byType(NoticeFilterChips), findsOneWidget);

      await tester.tap(find.widgetWithText(FilterChip, 'All'));
      await tester.pumpAndSettle();
      expect(find.byType(NoticeCard), findsNWidgets(2));
    });
  });

  group('the error view', () {
    testWidgets('offline: message, Retry, and the header stays', (
      tester,
    ) async {
      usePhone(tester);
      final repository = ScriptedNoticesRepository();
      await pumpApp(tester, repository: repository);

      repository.fail(NoticesFailureKind.offline);
      await tester.pumpAndSettle();

      expect(find.text("Couldn't load notices"), findsOneWidget);
      expect(find.text('Check your connection and try again.'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Retry'), findsOneWidget);
      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
      expect(find.text('Notices'), findsOneWidget);
      expect(find.byType(NoticesSkeleton), findsNothing);
    });

    testWidgets('a server error shows a friendly message, never raw text', (
      tester,
    ) async {
      usePhone(tester);
      final repository = ScriptedNoticesRepository();
      await pumpApp(tester, repository: repository);

      repository.fail(NoticesFailureKind.server);
      await tester.pumpAndSettle();

      expect(find.text("Couldn't load notices"), findsOneWidget);
      expect(
        find.text('Something went wrong. Please try again.'),
        findsOneWidget,
      );
      expect(find.textContaining('NoticesException'), findsNothing);
      expect(find.textContaining('Exception'), findsNothing);
    });

    testWidgets('an error that is not a NoticesException is still friendly', (
      tester,
    ) async {
      usePhone(tester);
      final repository = ScriptedNoticesRepository();
      await pumpApp(tester, repository: repository);

      repository.fetches.first.completeError(StateError('raw failure text'));
      await tester.pumpAndSettle();

      expect(
        find.text('Something went wrong. Please try again.'),
        findsOneWidget,
      );
      expect(find.textContaining('raw failure'), findsNothing);
    });

    testWidgets('Retry shows skeletons, then the list', (tester) async {
      usePhone(tester);
      final repository = ScriptedNoticesRepository();
      await pumpApp(tester, repository: repository);
      repository.fail();
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, 'Retry'));
      await tester.pump();

      expect(find.byType(NoticesSkeleton), findsOneWidget);
      expect(find.text("Couldn't load notices"), findsNothing);
      expect(repository.fetchCount, 2);

      repository.answer(sample());
      await tester.pumpAndSettle();
      expect(find.byType(NoticeCard), findsNWidgets(4));
    });

    testWidgets('Retry that fails again shows the error again', (tester) async {
      usePhone(tester);
      final repository = ScriptedNoticesRepository();
      await pumpApp(tester, repository: repository);
      repository.fail();
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, 'Retry'));
      await tester.pump();
      repository.fail();
      await tester.pumpAndSettle();

      expect(find.text("Couldn't load notices"), findsOneWidget);
      expect(repository.fetchCount, 2, reason: 'no automatic retries');
    });
  });

  group('pull to refresh', () {
    testWidgets('keeps the list on screen while it loads', (tester) async {
      usePhone(tester);
      final repository = await openScreen(tester);

      await pullToRefresh(tester);

      expect(repository.fetchCount, 2);
      expect(find.byType(NoticeCard), findsNWidgets(4));
      expect(find.byType(NoticesSkeleton), findsNothing);
    });

    testWidgets('shows the new list when it succeeds', (tester) async {
      usePhone(tester);
      final repository = await openScreen(tester);

      await pullToRefresh(tester);
      repository.answer(<Notice>[makeNotice('z'), ...sample()]);
      await tester.pumpAndSettle();

      expect(find.byType(NoticeCard), findsNWidgets(5));
      expect(card('z'), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('a failure keeps the list and shows a snackbar with Retry', (
      tester,
    ) async {
      usePhone(tester);
      final repository = await openScreen(tester);

      await pullToRefresh(tester);
      repository.fail();
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(SnackBar),
          matching: find.text("Couldn't load notices"),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(SnackBar),
          matching: find.text('Retry'),
        ),
        findsOneWidget,
      );
      expect(find.byType(NoticeCard), findsNWidgets(4), reason: 'list stays');
      expect(find.byType(FilledButton), findsNothing, reason: 'no error page');
    });

    testWidgets('Retry in the snackbar refreshes again', (tester) async {
      usePhone(tester);
      final repository = await openScreen(tester);
      await pullToRefresh(tester);
      repository.fail();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Retry'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(repository.fetchCount, 3);
      expect(find.byType(NoticeCard), findsNWidgets(4), reason: 'still there');

      repository.answer(<Notice>[makeNotice('z')]);
      await tester.pumpAndSettle();

      expect(find.byType(NoticeCard), findsOneWidget);
      expect(card('z'), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('a second failure shows the snackbar once, not twice', (
      tester,
    ) async {
      usePhone(tester);
      final repository = await openScreen(tester);
      await pullToRefresh(tester);
      repository.fail();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Retry'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      repository.fail();
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsOneWidget);
    });
  });

  group('English and Bangla', () {
    testWidgets('the language button switches the whole screen to Bangla', (
      tester,
    ) async {
      usePhone(tester);
      await openScreen(tester);

      await tester.tap(find.text('বাংলা'));
      await tester.pumpAndSettle();

      expect(find.text('নোটিশ'), findsOneWidget);
      expect(find.text('সব'), findsOneWidget);
      expect(find.text('অপঠিত'), findsOneWidget);
      expect(find.text('সব পড়া হিসেবে চিহ্নিত করুন'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
      expect(find.text('Notices'), findsNothing);
      // Notice text, time digits and category follow the language.
      expect(find.text('শিরোনাম a'), findsOneWidget);
      expect(inCard('a', find.text('আজ, ১৪:০৫ · পরীক্ষা')), findsOneWidget);
      expect(inCard('b', find.text('গতকাল, ০৯:৩০ · ক্লাস')), findsOneWidget);
      expect(find.text('নতুন'), findsNWidgets(2));
      // The badge uses Bangla digits.
      expect(
        find.descendant(
          of: find.widgetWithText(FilterChip, 'অপঠিত'),
          matching: find.text('২'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('the English button switches back', (tester) async {
      usePhone(tester);
      await openScreen(tester, locale: const Locale('bn'));
      expect(find.text('নোটিশ'), findsOneWidget);

      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();

      expect(find.text('Notices'), findsOneWidget);
      expect(find.text('Title a'), findsOneWidget);
      expect(find.text('বাংলা'), findsOneWidget);
    });

    testWidgets('an open card shows its Bangla body', (tester) async {
      usePhone(tester);
      await openScreen(tester, locale: const Locale('bn'));

      await tester.tap(find.text('শিরোনাম a'));
      await tester.pumpAndSettle();

      expect(find.text('বিবরণ a'), findsOneWidget);
    });

    testWidgets('the error and empty views are in Bangla too', (tester) async {
      usePhone(tester);
      final repository = ScriptedNoticesRepository();
      await pumpApp(tester, locale: const Locale('bn'), repository: repository);
      repository.fail();
      await tester.pumpAndSettle();

      expect(find.text('নোটিশ লোড করা যায়নি'), findsOneWidget);
      expect(
        find.text('আপনার ইন্টারনেট সংযোগ দেখে আবার চেষ্টা করুন।'),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(FilledButton, 'আবার চেষ্টা করুন'),
        findsOneWidget,
      );
    });

    testWidgets('"You\'re all caught up" in Bangla', (tester) async {
      usePhone(tester);
      await openScreen(
        tester,
        locale: const Locale('bn'),
        notices: <Notice>[makeNotice('a', isRead: true)],
      );

      await tester.tap(find.widgetWithText(FilterChip, 'অপঠিত'));
      await tester.pumpAndSettle();

      expect(find.text('আপনার সব নোটিশ পড়া হয়ে গেছে'), findsOneWidget);
    });
  });

  group('screen readers', () {
    testWidgets('a card reads title, state, time and category, with a hint', (
      tester,
    ) async {
      usePhone(tester);
      final handle = tester.ensureSemantics();
      await openScreen(tester);

      final closed = tester.getSemantics(
        find.bySemanticsLabel('Title a. Unread. Today, 14:05 · Exams'),
      );
      expect(closed.hint, 'Double tap to open');
      expect(closed.flagsCollection.isButton, isTrue);
      expect(closed.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);

      await tester.tap(find.text('Title a'));
      await tester.pumpAndSettle();

      // Opening marked it read, so the state word changes with it.
      final open = tester.getSemantics(
        find.bySemanticsLabel('Title a. Read. Today, 14:05 · Exams'),
      );
      expect(open.hint, 'Double tap to close');
      expect(find.bySemanticsLabel('Body a'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Title b. Read. Yesterday, 09:30 · Classes'),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('the badge says what it counts, once', (tester) async {
      usePhone(tester);
      final handle = tester.ensureSemantics();
      await openScreen(tester);

      expect(_unreadChipLabel(tester), 'Unread 2 unread notices');
      handle.dispose();
    });

    testWidgets('the badge says "1 unread notice" for one', (tester) async {
      usePhone(tester);
      final handle = tester.ensureSemantics();
      await openScreen(
        tester,
        notices: <Notice>[makeNotice('a'), makeNotice('b', isRead: true)],
      );

      expect(_unreadChipLabel(tester), 'Unread 1 unread notice');
      handle.dispose();
    });

    testWidgets('the Bangla badge label uses Bangla words and digits', (
      tester,
    ) async {
      usePhone(tester);
      final handle = tester.ensureSemantics();
      await openScreen(tester, locale: const Locale('bn'));

      expect(_unreadChipLabel(tester), 'অপঠিত ২ টি অপঠিত নোটিশ');
      handle.dispose();
    });

    testWidgets(
      'the title is a heading and the language button has a tooltip',
      (tester) async {
        usePhone(tester);
        final handle = tester.ensureSemantics();
        await openScreen(tester);

        final title = tester.getSemantics(find.text('Notices'));
        expect(title.flagsCollection.isHeader, isTrue);
        expect(find.byTooltip('Switch to Bangla'), findsOneWidget);
        handle.dispose();
      },
    );

    testWidgets('touch targets are at least 48 by 48 and labelled', (
      tester,
    ) async {
      usePhone(tester);
      final handle = tester.ensureSemantics();
      await openScreen(tester);

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('touch targets in the error view too', (tester) async {
      usePhone(tester);
      final handle = tester.ensureSemantics();
      final repository = ScriptedNoticesRepository();
      await pumpApp(tester, repository: repository);
      repository.fail();
      await tester.pumpAndSettle();

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });
  });

  group('large text and dark mode', () {
    for (final scale in <double>[2, 3]) {
      testWidgets(
        'the list, an open card and the chips fit at ${scale}x text',
        (tester) async {
          usePhone(tester, textScale: scale);
          await openScreen(tester);

          await scrollAndTap(tester, find.text('Title a'));

          expect(tester.takeException(), isNull);
          expect(find.text('Body a'), findsOneWidget);
          // Everything is reachable by scrolling.
          await scrollTo(tester, find.text('Title d'));
          expect(tester.takeException(), isNull);
        },
      );

      testWidgets('the Bangla screen fits at ${scale}x text', (tester) async {
        usePhone(tester, textScale: scale);
        await openScreen(tester, locale: const Locale('bn'));
        await scrollAndTap(tester, find.text('শিরোনাম a'));

        expect(tester.takeException(), isNull);
        expect(find.text('বিবরণ a'), findsOneWidget);
      });

      testWidgets(
        'the loading, empty, caught-up and error views fit at ${scale}x',
        (tester) async {
          usePhone(tester, textScale: scale);
          final repository = ScriptedNoticesRepository();
          await pumpApp(tester, repository: repository);
          expect(tester.takeException(), isNull, reason: 'loading');

          repository.fail();
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: 'error');
          expect(find.widgetWithText(FilledButton, 'Retry'), findsOneWidget);

          await scrollAndTap(
            tester,
            find.widgetWithText(FilledButton, 'Retry'),
          );
          repository.answer(<Notice>[makeNotice('a', isRead: true)]);
          await tester.pumpAndSettle();
          await scrollAndTap(tester, find.widgetWithText(FilterChip, 'Unread'));
          expect(tester.takeException(), isNull, reason: 'caught up');
          expect(find.text("You're all caught up"), findsOneWidget);

          await pullToRefresh(tester);
          repository.answer(const <Notice>[]);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: 'empty');
          expect(find.text('No notices yet'), findsOneWidget);
        },
      );
    }

    testWidgets(
      'the dark theme draws unread and read cards with its own colours',
      (tester) async {
        usePhone(tester);
        tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
        await openScreen(tester);

        Color? surfaceOf(String id) => tester
            .widget<Material>(inCard(id, find.byType(Material)).first)
            .color;

        expect(surfaceOf('a'), AppColors.dark.primaryContainer);
        expect(surfaceOf('b'), AppColors.dark.surfaceContainer);
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('the debug panel', () {
    testWidgets('does not exist without debug controls', (tester) async {
      usePhone(tester);
      await openScreen(tester);

      expect(find.byTooltip('Mock API controls'), findsNothing);
      expect(find.byIcon(Icons.bug_report_outlined), findsNothing);
    });

    testWidgets('opens and flips the switches of the mock', (tester) async {
      usePhone(tester);
      final controls = MockApiControls();
      await openScreen(
        tester,
        overrides: <Override>[
          apiDebugControlsProvider.overrideWithValue(controls),
        ],
      );

      await tester.tap(find.byTooltip('Mock API controls'));
      await tester.pumpAndSettle();

      expect(find.text('Fail the next load'), findsOneWidget);
      expect(find.text('Fail the next save'), findsOneWidget);
      expect(find.text('Empty the next load'), findsOneWidget);

      await tester.tap(find.text('Fail the next load'));
      await tester.pumpAndSettle();
      expect(controls.failNextLoad, isTrue);
      expect(controls.failNextSave, isFalse);

      await tester.tap(find.text('Empty the next load'));
      await tester.pumpAndSettle();
      expect(controls.emptyNextLoad, isTrue);

      await tester.tap(find.text('Fail the next load'));
      await tester.pumpAndSettle();
      expect(
        controls.failNextLoad,
        isFalse,
        reason: 'a second tap turns it off',
      );
    });

    testWidgets('shows a switch that is already on', (tester) async {
      usePhone(tester);
      final controls = MockApiControls()..failNextSave = true;
      await openScreen(
        tester,
        overrides: <Override>[
          apiDebugControlsProvider.overrideWithValue(controls),
        ],
      );

      await tester.tap(find.byTooltip('Mock API controls'));
      await tester.pumpAndSettle();

      final tile = tester.widget<SwitchListTile>(
        find.widgetWithText(SwitchListTile, 'Fail the next save'),
      );
      expect(tile.value, isTrue);
    });

    testWidgets('fits at large text', (tester) async {
      usePhone(tester, textScale: 3);
      await openScreen(
        tester,
        overrides: <Override>[
          apiDebugControlsProvider.overrideWithValue(MockApiControls()),
        ],
      );

      await scrollAndTap(tester, find.byTooltip('Mock API controls'));

      expect(tester.takeException(), isNull);
      expect(find.text('Fail the next load'), findsOneWidget);
    });
  });
}
