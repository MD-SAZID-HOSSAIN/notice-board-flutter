import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_board/app/router.dart';
import 'package:notice_board/app/theme/app_theme.dart';
import 'package:notice_board/l10n/locale_keys.g.dart';

/// The root widget. It must sit under `EasyLocalization` and a `ProviderScope`.
class NoticeBoardApp extends ConsumerWidget {
  const NoticeBoardApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => LocaleKeys.notices_title.tr(),
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      routerConfig: router,
      locale: context.locale,
      supportedLocales: context.supportedLocales,
      // easy_localization still returns the legacy delegate list, which does
      // not include the Material widget strings now that Material lives in
      // package:material_ui. Keep its own delegate and add the Material ones.
      localizationsDelegates: <LocalizationsDelegate<dynamic>>[
        context.localizationDelegates.first,
        ...GlobalMaterialLocalizations.delegates,
      ],
    );
  }
}
