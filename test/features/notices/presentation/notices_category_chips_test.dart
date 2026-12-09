import 'dart:ui' show Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_board/features/notices/domain/notice.dart';
import 'package:notice_board/features/notices/presentation/widgets/notice_card.dart';
import 'package:notice_board/features/notices/presentation/widgets/notice_filter_chips.dart';

import '../../../helpers/notice_fixtures.dart';
import '../../../helpers/screen_helpers.dart';

/// Two exams, two classes, two general notices. e1, k1 and g1 are unread, so
/// the badge says 3 whichever chip is selected.
List<Notice> mixed() => <Notice>[
  makeNotice('e1', category: NoticeCategory.exams),
  makeNotice('e2', category: NoticeCategory.exams, isRead: true),
  makeNotice('k1', category: NoticeCategory.classes),
  makeNotice('k2', category: NoticeCategory.classes, isRead: true),
  makeNotice('g1'),
  makeNotice('g2', isRead: true),
];

Finder chip(String label) => find.widgetWithText(FilterChip, label);

Future<void> choose(WidgetTester tester, String label) async {
  await tester.tap(chip(label));
  await tester.pumpAndSettle();
}

bool isSelected(WidgetTester tester, String label) =>
    tester.widget<FilterChip>(chip(label)).selected;

/// The ids of the cards on screen, top to bottom.
List<String> shownIds(WidgetTester tester) => tester
    .widgetList<NoticeCard>(find.byType(NoticeCard))
    .map((c) => c.notice.id)
    .toList();

void main() {
  group('the chip row', () {
    testWidgets('has All, Unread, Exams and Classes, in that order', (
      tester,
    ) async {
      usePhone(tester);
      await openScreen(tester, notices: mixed());

      final labels = <String>[
        for (var i = 0; i < 4; i++)
          tester
              .widget<Text>(
                find
                    .descendant(
                      of: find.byType(FilterChip).at(i),
                      matching: find.byType(Text),
                    )
                    .first,
              )
              .data!,
      ];
      expect(labels, <String>['All', 'Unread', 'Exams', 'Classes']);
      expect(find.byType(FilterChip), findsNWidgets(4));
    });

    testWidgets('starts on All, and only one chip is selected at a time', (
      tester,
    ) async {
      usePhone(tester);
      await openScreen(tester, notices: mixed());
      expect(
        <bool>[
          for (final l in ['All', 'Unread', 'Exams', 'Classes'])
            isSelected(tester, l),
        ],
        [true, false, false, false],
      );

      await choose(tester, 'Exams');
      expect(
        <bool>[
          for (final l in ['All', 'Unread', 'Exams', 'Classes'])
            isSelected(tester, l),
        ],
        [false, false, true, false],
      );

      await choose(tester, 'Classes');
      expect(
        <bool>[
          for (final l in ['All', 'Unread', 'Exams', 'Classes'])
            isSelected(tester, l),
        ],
        [false, false, false, true],
      );

      await choose(tester, 'Unread');
      expect(
        <bool>[
          for (final l in ['All', 'Unread', 'Exams', 'Classes'])
            isSelected(tester, l),
        ],
        [false, true, false, false],
      );
    });

    testWidgets('a selected chip says so to a screen reader', (tester) async {
      usePhone(tester);
      final handle = tester.ensureSemantics();
      await openScreen(tester, notices: mixed());
      await choose(tester, 'Exams');

      expect(
        tester.getSemantics(chip('Exams')).flagsCollection.isSelected,
        Tristate.isTrue,
      );
      expect(
        tester.getSemantics(chip('All')).flagsCollection.isSelected,
        Tristate.isFalse,
      );
      handle.dispose();
    });
  });

  group('the filters', () {
    testWidgets('All shows everything', (tester) async {
      usePhone(tester);
      await openScreen(tester, notices: mixed());

      expect(shownIds(tester), ['e1', 'e2', 'k1', 'k2', 'g1', 'g2']);
    });

    testWidgets('Unread shows the unread notices of every category', (
      tester,
    ) async {
      usePhone(tester);
      await openScreen(tester, notices: mixed());

      await choose(tester, 'Unread');

      expect(shownIds(tester), ['e1', 'k1', 'g1']);
    });

    testWidgets('Exams shows the exam notices, read and unread', (
      tester,
    ) async {
      usePhone(tester);
      await openScreen(tester, notices: mixed());

      await choose(tester, 'Exams');

      expect(shownIds(tester), ['e1', 'e2']);
    });

    testWidgets('Classes shows the class notices, read and unread', (
      tester,
    ) async {
      usePhone(tester);
      await openScreen(tester, notices: mixed());

      await choose(tester, 'Classes');

      expect(shownIds(tester), ['k1', 'k2']);
    });

    testWidgets(
      'general notices show under All and Unread but not Exams or Classes',
      (tester) async {
        usePhone(tester);
        await openScreen(tester, notices: mixed());
        expect(card('g2'), findsOneWidget);

        await choose(tester, 'Exams');
        expect(card('g1'), findsNothing);
        expect(card('g2'), findsNothing);

        await choose(tester, 'Classes');
        expect(card('g1'), findsNothing);
        expect(card('g2'), findsNothing);

        await choose(tester, 'Unread');
        expect(card('g1'), findsOneWidget);
      },
    );

    testWidgets('All brings everything back after a category', (tester) async {
      usePhone(tester);
      await openScreen(tester, notices: mixed());
      await choose(tester, 'Exams');

      await choose(tester, 'All');

      expect(shownIds(tester), ['e1', 'e2', 'k1', 'k2', 'g1', 'g2']);
    });

    testWidgets('a card keeps its category in its subtitle under the chip', (
      tester,
    ) async {
      usePhone(tester);
      await openScreen(tester, notices: mixed());

      await choose(tester, 'Exams');

      expect(inCard('e1', find.text('Today, 14:05 · Exams')), findsOneWidget);
    });
  });

  group('the badge stays correct on every chip', () {
    testWidgets('it counts every unread notice, whichever chip is selected', (
      tester,
    ) async {
      usePhone(tester);
      await openScreen(tester, notices: mixed());

      for (final label in ['All', 'Unread', 'Exams', 'Classes', 'All']) {
        await choose(tester, label);
        expect(badgeText(tester), '3', reason: 'after choosing $label');
      }
    });

    testWidgets('only the Unread chip has a badge', (tester) async {
      usePhone(tester);
      await openScreen(tester, notices: mixed());
      await choose(tester, 'Exams');

      for (final label in ['All', 'Exams', 'Classes']) {
        final digits = find.descendant(
          of: chip(label),
          matching: find.text('3'),
        );
        expect(digits, findsNothing, reason: label);
      }
      expect(badgeText(tester), '3');
    });

    testWidgets('opening an unread card on Exams counts it down at once', (
      tester,
    ) async {
      usePhone(tester);
      await openScreen(tester, notices: mixed());
      await choose(tester, 'Exams');

      await tester.tap(find.text('Title e1'));
      await tester.pump();

      expect(badgeText(tester), '2');
      expect(inCard('e1', find.text('New')), findsNothing);
      expect(card('e1'), findsOneWidget, reason: 'it stays under Exams');
    });

    testWidgets('a failed save on Classes brings the badge and the card back', (
      tester,
    ) async {
      usePhone(tester);
      final repository = await openScreen(tester, notices: mixed());
      await choose(tester, 'Classes');
      await tester.tap(find.text('Title k1'));
      await tester.pumpAndSettle();
      expect(badgeText(tester), '2');

      await endSave(tester, repository, repository.saves.single, ok: false);

      expect(badgeText(tester), '3');
      expect(inCard('k1', find.text('New')), findsOneWidget);
      expect(inSnackBar(find.text("Couldn't mark as read")), findsOneWidget);
    });

    testWidgets(
      'Mark all read on Exams marks every notice, not only the exams',
      (tester) async {
        usePhone(tester);
        await openScreen(tester, notices: mixed());
        await choose(tester, 'Exams');

        await tapMarkAll(tester);

        expect(badgeText(tester), isNull, reason: 'the badge counts them all');
        await choose(tester, 'All');
        expect(find.text('New'), findsNothing);
        await choose(tester, 'Unread');
        expect(find.text("You're all caught up"), findsOneWidget);
      },
    );

    testWidgets(
      'after Unread empties, the category chips still show their notices',
      (tester) async {
        usePhone(tester);
        await openScreen(tester, notices: mixed());
        await tapMarkAll(tester);

        await choose(tester, 'Unread');
        expect(find.text("You're all caught up"), findsOneWidget);
        await choose(tester, 'Exams');

        expect(shownIds(tester), ['e1', 'e2']);
        expect(find.text("You're all caught up"), findsNothing);
      },
    );
  });

  group('open cards and chips', () {
    testWidgets('changing the chip closes the open card', (tester) async {
      usePhone(tester);
      await openScreen(tester, notices: mixed());
      await tester.tap(find.text('Title e1'));
      await tester.pumpAndSettle();
      expect(find.text('Body e1'), findsOneWidget);

      await choose(tester, 'Exams');

      expect(find.text('Body e1'), findsNothing);
    });

    testWidgets('on Unread an open card stays until it is closed, as before', (
      tester,
    ) async {
      usePhone(tester);
      await openScreen(tester, notices: mixed());
      await choose(tester, 'Unread');

      await tester.tap(find.text('Title e1'));
      await tester.pumpAndSettle();
      expect(card('e1'), findsOneWidget);

      await tester.tap(find.text('Title e1'));
      await tester.pumpAndSettle();
      expect(card('e1'), findsNothing);
    });
  });

  group('a category with nothing in it', () {
    testWidgets('says "No notices yet" and keeps the chips', (tester) async {
      usePhone(tester);
      await openScreen(
        tester,
        notices: <Notice>[makeNotice('e1', category: NoticeCategory.exams)],
      );

      await choose(tester, 'Classes');

      expect(find.text('No notices yet'), findsOneWidget);
      expect(find.text("You're all caught up"), findsNothing);
      expect(find.byType(NoticeFilterChips), findsOneWidget);
      expect(find.byType(NoticeCard), findsNothing);

      await choose(tester, 'All');
      expect(find.byType(NoticeCard), findsOneWidget);
    });

    testWidgets('a category of only read notices still shows them', (
      tester,
    ) async {
      usePhone(tester);
      await openScreen(
        tester,
        notices: <Notice>[
          makeNotice('e1', category: NoticeCategory.exams, isRead: true),
          makeNotice('g1'),
        ],
      );

      await choose(tester, 'Exams');

      expect(shownIds(tester), ['e1']);
      expect(find.text("You're all caught up"), findsNothing);
    });
  });

  group('refresh keeps the chip', () {
    testWidgets('a refresh on Exams stays on Exams and shows new exams', (
      tester,
    ) async {
      usePhone(tester);
      final repository = await openScreen(tester, notices: mixed());
      await choose(tester, 'Exams');

      await pullToRefresh(tester);
      repository.answer(<Notice>[
        makeNotice('e3', category: NoticeCategory.exams),
        ...mixed(),
      ]);
      await tester.pumpAndSettle();

      expect(isSelected(tester, 'Exams'), isTrue);
      expect(shownIds(tester), ['e3', 'e1', 'e2']);
      expect(badgeText(tester), '4');
    });

    testWidgets('a failed refresh keeps the chip and the list', (tester) async {
      usePhone(tester);
      final repository = await openScreen(tester, notices: mixed());
      await choose(tester, 'Classes');

      await pullToRefresh(tester);
      repository.fail();
      await tester.pumpAndSettle();

      expect(isSelected(tester, 'Classes'), isTrue);
      expect(shownIds(tester), ['k1', 'k2']);
      expect(find.byType(SnackBar), findsOneWidget);
    });
  });

  group('English and Bangla', () {
    testWidgets('the chips and their lists work in Bangla', (tester) async {
      usePhone(tester);
      await openScreen(tester, notices: mixed(), locale: const Locale('bn'));

      expect(chip('সব'), findsOneWidget);
      expect(chip('অপঠিত'), findsOneWidget);
      expect(chip('পরীক্ষা'), findsOneWidget);
      expect(chip('ক্লাস'), findsOneWidget);

      await tester.tap(chip('পরীক্ষা'));
      await tester.pumpAndSettle();

      expect(shownIds(tester), ['e1', 'e2']);
      expect(
        find.descendant(of: chip('অপঠিত'), matching: find.text('৩')),
        findsOneWidget,
        reason: 'the badge is in Bangla digits and unchanged',
      );
    });

    testWidgets('the language switch keeps the selected chip', (tester) async {
      usePhone(tester);
      await openScreen(tester, notices: mixed());
      await choose(tester, 'Exams');

      await tester.tap(find.text('বাংলা'));
      await tester.pumpAndSettle();

      expect(tester.widget<FilterChip>(chip('পরীক্ষা')).selected, isTrue);
      expect(shownIds(tester), ['e1', 'e2']);
    });

    testWidgets('an empty category says "No notices yet" in Bangla', (
      tester,
    ) async {
      usePhone(tester);
      await openScreen(
        tester,
        notices: <Notice>[makeNotice('e1', category: NoticeCategory.exams)],
        locale: const Locale('bn'),
      );

      await tester.tap(chip('ক্লাস'));
      await tester.pumpAndSettle();

      expect(find.text('এখনও কোনো নোটিশ নেই'), findsOneWidget);
    });
  });

  group('large text and touch targets', () {
    for (final scale in <double>[2, 3]) {
      testWidgets('four chips fit and work at ${scale}x text', (tester) async {
        usePhone(tester, textScale: scale);
        await openScreen(tester, notices: mixed());

        await scrollAndTap(tester, chip('Exams'));
        expect(tester.takeException(), isNull);
        await scrollTo(tester, card('e2'));
        expect(card('e1'), findsOneWidget);
        expect(card('k1'), findsNothing);

        await scrollAndTap(tester, chip('Classes'));
        expect(tester.takeException(), isNull);
        await scrollTo(tester, card('k2'));
        expect(card('k1'), findsOneWidget);
        expect(card('e1'), findsNothing);
      });
    }

    testWidgets('every chip is a labelled touch target of at least 48 dp', (
      tester,
    ) async {
      usePhone(tester);
      final handle = tester.ensureSemantics();
      await openScreen(tester, notices: mixed());

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });
  });
}
