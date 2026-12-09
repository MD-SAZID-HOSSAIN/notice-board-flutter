import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_board/app/theme/app_spacing.dart';
import 'package:notice_board/features/notices/domain/notice.dart';
import 'package:notice_board/features/notices/presentation/notice_formatting.dart';
import 'package:notice_board/l10n/locale_keys.g.dart';

/// One notice. Tapping the header opens the card in place and shows the body.
///
/// Unread is told apart without colour: a "New" text label, a bolder title and
/// a heavier border. Read cards fade by a lighter weight, a quieter surface and
/// a dimmed icon tile, and their text keeps a contrast of at least 4.5:1 (D-10).
class NoticeCard extends StatelessWidget {
  const NoticeCard({
    super.key,
    required this.notice,
    required this.serverTime,
    required this.isOpen,
    required this.onToggle,
  });

  final Notice notice;

  /// "Now", for the relative time in the subtitle.
  final DateTime serverTime;

  final bool isOpen;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final spacing = context.spacing;
    final languageCode = context.locale.languageCode;

    final unread = !notice.isRead;
    final background = unread
        ? scheme.primaryContainer
        : scheme.surfaceContainer;
    final foreground = unread
        ? scheme.onPrimaryContainer
        : scheme.onSurfaceVariant;

    final title = notice.title.forLanguage(languageCode);
    final subtitle = noticeSubtitle(notice, serverTime, languageCode);
    final state = unread
        ? LocaleKeys.notice_state_unread.tr()
        : LocaleKeys.notice_state_read.tr();
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 200);

    const tileSize = 44.0;

    return Material(
      color: background,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: unread ? scheme.primary : scheme.outlineVariant,
          width: unread ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Semantics(
            container: true,
            button: true,
            expanded: isOpen,
            label: '$title. $state. $subtitle',
            hint: isOpen
                ? LocaleKeys.notice_hint_close.tr()
                : LocaleKeys.notice_hint_open.tr(),
            onTap: onToggle,
            excludeSemantics: true,
            child: InkWell(
              onTap: onToggle,
              child: Padding(
                padding: EdgeInsets.all(spacing.lg),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(
                      width: tileSize,
                      height: tileSize,
                      decoration: BoxDecoration(
                        color: unread
                            ? scheme.primary
                            : scheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        categoryIcon(notice.category),
                        color: unread
                            ? scheme.onPrimary
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                    SizedBox(width: spacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  title,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: foreground,
                                    fontWeight: unread
                                        ? FontWeight.w700
                                        : FontWeight.w400,
                                  ),
                                ),
                              ),
                              if (unread) ...<Widget>[
                                SizedBox(width: spacing.sm),
                                const _NewLabel(),
                              ],
                            ],
                          ),
                          SizedBox(height: spacing.xs),
                          Text(
                            subtitle,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: foreground,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: spacing.sm),
                    Icon(
                      isOpen ? Icons.expand_less : Icons.expand_more,
                      color: foreground,
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: duration,
            curve: Curves.easeInOut,
            alignment: Alignment.topCenter,
            child: isOpen
                ? Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: spacing.lg + tileSize + spacing.md,
                      end: spacing.lg,
                      bottom: spacing.lg,
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      child: Text(
                        notice.body.forLanguage(languageCode),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: foreground,
                          height: 1.4,
                        ),
                      ),
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

/// The "New" text label on an unread card.
class _NewLabel extends StatelessWidget {
  const _NewLabel();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final spacing = context.spacing;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.primary,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: spacing.sm,
          vertical: spacing.xs / 2,
        ),
        child: Text(
          LocaleKeys.notices_new_label.tr(),
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: scheme.onPrimary, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
