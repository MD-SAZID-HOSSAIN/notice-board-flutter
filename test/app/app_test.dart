import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_board/app/theme/app_colors.dart';
import 'package:notice_board/app/theme/app_spacing.dart';
import 'package:notice_board/features/notices/presentation/notices_screen.dart';
import 'package:notice_board/l10n/locale_keys.g.dart';

import '../helpers/pump_app.dart';

void main() {
  testWidgets('shows the Notices screen with its header', (tester) async {
    await pumpApp(tester);

    expect(find.byType(NoticesScreen), findsOneWidget);
    expect(find.text('Notices'), findsOneWidget);
    // The default fake repository has no notices, so this is the empty state.
    expect(find.text('No notices yet'), findsOneWidget);
  });

  for (final code in <String>['en', 'bn']) {
    testWidgets('never shows a raw translation key ($code)', (tester) async {
      await pumpApp(tester, locale: Locale(code));

      final texts = tester
          .widgetList<Text>(find.byType(Text))
          .map((text) => text.data ?? '')
          .toList();
      expect(texts, isNotEmpty);
      for (final text in texts) {
        expect(
          text,
          isNot(matches(RegExp(r'^[a-z_]+\.[a-z_.]+$'))),
          reason: 'looks like a translation key: $text',
        );
      }
      expect(find.text(LocaleKeys.notices_title), findsNothing);
    });
  }

  testWidgets('uses the light theme in light mode', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await pumpApp(tester);

    final context = tester.element(find.byType(NoticesScreen));
    expect(Theme.of(context).colorScheme.primary, AppColors.light.primary);
    expect(Theme.of(context).extension<AppSpacing>(), isNotNull);
  });

  testWidgets('uses the dark theme in dark mode', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await pumpApp(tester);

    final context = tester.element(find.byType(NoticesScreen));
    expect(Theme.of(context).colorScheme.primary, AppColors.dark.primary);
  });

  testWidgets('the header survives very large text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpApp(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('Notices'), findsOneWidget);
  });
}
