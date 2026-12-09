import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_board/app/theme/app_spacing.dart';
import 'package:notice_board/features/notices/domain/notice.dart';
import 'package:notice_board/features/notices/domain/notice_filter.dart';
import 'package:notice_board/features/notices/presentation/notice_formatting.dart';
import 'package:notice_board/l10n/locale_keys.g.dart';

/// The filter chips, in the order of the wireframe: All, Unread, Exams, Classes.
/// Only the Unread chip carries the unread count (D-07), and it counts every
/// unread notice, whichever chip is selected.
///
/// A selected chip shows a check mark as well as its fill, so the choice does
/// not rest on colour alone.
class NoticeFilterChips extends StatelessWidget {
  const NoticeFilterChips({
    super.key,
    required this.selected,
    required this.unreadCount,
    required this.onSelected,
  });

  final NoticeFilter selected;
  final int unreadCount;
  final ValueChanged<NoticeFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: spacing.lg,
        vertical: spacing.sm,
      ),
      child: Wrap(
        spacing: spacing.xs + 2,
        runSpacing: spacing.sm,
        children: <Widget>[
          _FilterChip(
            label: Text(LocaleKeys.filter_all.tr()),
            isSelected: selected == NoticeFilter.all,
            onTap: () => onSelected(NoticeFilter.all),
          ),
          _FilterChip(
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                // Flexible, so at large text the word wraps instead of pushing the
                // badge past the chip's edge.
                Flexible(child: Text(LocaleKeys.filter_unread.tr())),
                if (unreadCount > 0) ...<Widget>[
                  SizedBox(width: spacing.sm),
                  _CountBadge(count: unreadCount),
                ],
              ],
            ),
            isSelected: selected == NoticeFilter.unread,
            onTap: () => onSelected(NoticeFilter.unread),
          ),
          _FilterChip(
            label: Text(categoryLabel(NoticeCategory.exams)),
            isSelected: selected == NoticeFilter.exams,
            onTap: () => onSelected(NoticeFilter.exams),
          ),
          _FilterChip(
            label: Text(categoryLabel(NoticeCategory.classes)),
            isSelected: selected == NoticeFilter.classes,
            onTap: () => onSelected(NoticeFilter.classes),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final Widget label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return FilterChip(
      label: label,
      selected: isSelected,
      showCheckmark: true,
      // Tight padding, so the four chips of the wireframe share one row on a
      // phone. At large text they wrap onto more rows instead of clipping.
      padding: const EdgeInsets.symmetric(horizontal: 4),
      labelPadding: const EdgeInsets.symmetric(horizontal: 4),
      checkmarkColor: scheme.onPrimary,
      selectedColor: scheme.primary,
      backgroundColor: scheme.surface,
      side: BorderSide(color: isSelected ? scheme.primary : scheme.outline),
      labelStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: isSelected ? scheme.onPrimary : scheme.onSurface,
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
      ),
      // Tapping the chip that is already selected keeps it selected.
      onSelected: (_) => onTap(),
    );
  }
}

/// The unread count. Hidden at zero by the caller. Its screen reader label says
/// what the number counts; the digits are not read twice.
class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final spacing = context.spacing;
    final languageCode = context.locale.languageCode;
    final digits = NumberFormat.decimalPattern(languageCode);

    return Semantics(
      label: LocaleKeys.filter_unread_count.plural(count, format: digits),
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.error,
          borderRadius: BorderRadius.circular(999),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 22),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: spacing.sm - 2,
              vertical: 1,
            ),
            child: Text(
              localizedCount(count, languageCode),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: scheme.onError,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
