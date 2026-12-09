import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_board/features/notices/domain/notice.dart';

import 'notice_fixtures.dart';
import 'pump_app.dart';

/// Four notices: a and c are unread, b and d are read.
List<Notice> sample() => <Notice>[
  makeNotice('a', category: NoticeCategory.exams),
  makeNotice(
    'b',
    category: NoticeCategory.classes,
    isRead: true,
    publishedAt: DateTime(2026, 12, 8, 9, 30),
  ),
  makeNotice('c', publishedAt: DateTime(2026, 12, 7, 9)),
  makeNotice('d', isRead: true, publishedAt: DateTime(2026, 12, 9, 8)),
];

Finder card(String id) => find.byKey(ValueKey<String>(id));

Finder inCard(String id, Finder matching) =>
    find.descendant(of: card(id), matching: matching);

/// Pumps the app and answers the first load with [notices].
Future<ScriptedNoticesRepository> openScreen(
  WidgetTester tester, {
  List<Notice>? notices,
  Locale locale = const Locale('en'),
  List<Override> overrides = const <Override>[],
}) async {
  final repository = ScriptedNoticesRepository();
  await pumpApp(
    tester,
    locale: locale,
    repository: repository,
    overrides: overrides,
  );
  repository.answer(notices ?? sample());
  await tester.pumpAndSettle();
  return repository;
}

/// Drags the list down from its top, as a thumb does.
Future<void> pullToRefresh(WidgetTester tester) async {
  // A pull only refreshes when it starts at the top, so go there first.
  final position = tester
      .state<ScrollableState>(find.byType(Scrollable).first)
      .position;
  if (position.pixels > 0) {
    position.jumpTo(0);
    await tester.pump();
  }
  await tester.fling(find.byType(CustomScrollView), const Offset(0, 300), 1000);
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

/// Scrolls the list until [finder] exists and is on screen. At large text sizes
/// the header and chips fill the screen, and the list builds only what is near
/// the screen, so a card or button can start out not built at all.
Future<void> scrollTo(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    // It may be above the current position, so start from the top.
    tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position
        .jumpTo(0);
    await tester.pump();
  }
  for (var i = 0; i < 60 && finder.evaluate().isEmpty; i++) {
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -200));
    await tester.pump();
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

/// Scrolls to [finder], then taps it.
Future<void> scrollAndTap(WidgetTester tester, Finder finder) async {
  await scrollTo(tester, finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// A phone-sized screen at the given text scale.
void usePhone(WidgetTester tester, {double textScale = 1}) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

Finder inSnackBar(Finder matching) =>
    find.descendant(of: find.byType(SnackBar), matching: matching);

/// The digits in the Unread chip's badge, or null when there is no badge.
String? badgeText(WidgetTester tester) {
  final chip = find.widgetWithText(FilterChip, 'Unread');
  final texts = tester
      .widgetList<Text>(find.descendant(of: chip, matching: find.byType(Text)))
      .map((t) => t.data!)
      .where((t) => t != 'Unread')
      .toList();
  return texts.isEmpty ? null : texts.single;
}

bool markAllEnabled(WidgetTester tester) =>
    tester
        .widget<TextButton>(find.widgetWithText(TextButton, 'Mark all read'))
        .onPressed !=
    null;

Future<void> tapMarkAll(WidgetTester tester) async {
  await tester.tap(find.widgetWithText(TextButton, 'Mark all read'));
  await tester.pumpAndSettle();
}

Future<void> tapRetry(WidgetTester tester) async {
  await tester.tap(inSnackBar(find.text('Retry')));
  await tester.pumpAndSettle();
}

/// Ends [call] and lets the screen catch up.
Future<void> endSave(
  WidgetTester tester,
  ScriptedNoticesRepository repository,
  SaveCall call, {
  required bool ok,
}) async {
  ok ? repository.succeedSave(call) : repository.failSave(call);
  await tester.pumpAndSettle();
}
