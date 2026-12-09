import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_board/app/app.dart';
import 'package:notice_board/app/provider_config.dart';
import 'package:notice_board/features/notices/data/create_mock_notices_repository.dart';
import 'package:notice_board/features/notices/data/mock/mock_api_controls.dart';
import 'package:notice_board/features/notices/domain/api_debug_controls.dart';
import 'package:notice_board/features/notices/domain/notices_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  // Day and time names for every language, so Bangla dates and digits work.
  await initializeDateFormatting();

  // The debug switch exists only in debug builds (D-03). The debug panel on the
  // screen flips it through the domain's ApiDebugControls.
  final MockApiControls? debugControls = kDebugMode ? MockApiControls() : null;

  final repository = await createMockNoticesRepository(controls: debugControls);

  runApp(
    EasyLocalization(
      supportedLocales: const <Locale>[Locale('en'), Locale('bn')],
      fallbackLocale: const Locale('en'),
      path: 'assets/translations',
      useOnlyLangCode: true,
      // A missing or empty key falls back to English, never a raw key.
      useFallbackTranslations: true,
      useFallbackTranslationsForEmptyResources: true,
      child: ProviderScope(
        retry: noRetry,
        overrides: [
          noticesRepositoryProvider.overrideWithValue(repository),
          apiDebugControlsProvider.overrideWithValue(debugControls),
        ],
        child: const NoticeBoardApp(),
      ),
    ),
  );
}
