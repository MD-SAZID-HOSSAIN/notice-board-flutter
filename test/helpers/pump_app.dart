import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:notice_board/app/app.dart';
import 'package:notice_board/app/provider_config.dart';
import 'package:notice_board/features/notices/domain/notices_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes.dart';
import 'file_asset_loader.dart';

/// Pumps the whole app the way `main.dart` builds it: easy_localization, a
/// provider scope with retry off, and the repository overridden.
Future<void> pumpApp(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  NoticesRepository repository = const FakeNoticesRepository(),
  List<Override> overrides = const <Override>[],
}) async {
  // Start from nothing, so a second call in one test is a fresh app start
  // (a restart), not an update of the first one.
  await tester.pumpWidget(const SizedBox.shrink());

  // easy_localization keeps the chosen language in shared_preferences.
  SharedPreferences.setMockInitialValues(<String, Object>{});
  await tester.runAsync(EasyLocalization.ensureInitialized);
  // Bangla day names and digits, as main.dart sets up.
  await tester.runAsync(initializeDateFormatting);

  await tester.pumpWidget(
    EasyLocalization(
      supportedLocales: const <Locale>[Locale('en'), Locale('bn')],
      fallbackLocale: const Locale('en'),
      startLocale: locale,
      path: 'assets/translations',
      assetLoader: const FileAssetLoader(),
      useOnlyLangCode: true,
      useFallbackTranslations: true,
      useFallbackTranslationsForEmptyResources: true,
      child: ProviderScope(
        retry: noRetry,
        overrides: <Override>[
          noticesRepositoryProvider.overrideWithValue(repository),
          ...overrides,
        ],
        child: const NoticeBoardApp(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
