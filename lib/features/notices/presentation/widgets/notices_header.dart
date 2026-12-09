import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_board/app/theme/app_spacing.dart';
import 'package:notice_board/features/notices/domain/api_debug_controls.dart';
import 'package:notice_board/features/notices/presentation/widgets/debug_panel.dart';
import 'package:notice_board/l10n/locale_keys.g.dart';

/// The title and the actions beside it.
///
/// It is a `Wrap`, not an app bar, so at large text sizes the actions move to a
/// second line instead of being clipped.
class NoticesHeader extends ConsumerWidget {
  const NoticesHeader({super.key, this.onMarkAllRead});

  /// What "Mark all read" does. Null disables the button, which the screen does
  /// while nothing is unread or a Mark all read is already running.
  final VoidCallback? onMarkAllRead;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacing = context.spacing;
    final textTheme = Theme.of(context).textTheme;
    final debugControls = ref.watch(apiDebugControlsProvider);

    final languageCode = context.locale.languageCode;
    final otherLanguage = Locale(languageCode == 'bn' ? 'en' : 'bn');

    return Padding(
      padding: EdgeInsets.fromLTRB(
        spacing.lg,
        spacing.lg,
        spacing.lg,
        spacing.sm,
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: spacing.sm,
        runSpacing: spacing.xs,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(
              LocaleKeys.notices_title.tr(),
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: spacing.xs,
            children: <Widget>[
              TextButton(
                onPressed: onMarkAllRead,
                child: Text(LocaleKeys.notices_mark_all_read.tr()),
              ),
              Tooltip(
                message: LocaleKeys.language_tooltip.tr(),
                child: TextButton.icon(
                  onPressed: () => context.setLocale(otherLanguage),
                  icon: const Icon(Icons.translate),
                  label: Text(LocaleKeys.language_label.tr()),
                ),
              ),
              if (debugControls != null)
                IconButton(
                  tooltip: LocaleKeys.debug_title.tr(),
                  icon: const Icon(Icons.bug_report_outlined),
                  onPressed: () => showDebugPanel(context, debugControls),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
