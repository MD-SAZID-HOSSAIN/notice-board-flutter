import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_board/app/theme/app_spacing.dart';
import 'package:notice_board/l10n/locale_keys.g.dart';

/// Five placeholder rows while the first load runs and there is nothing to show.
///
/// The rows are still on purpose: a moving shimmer would never let widget tests
/// settle and adds nothing a screen reader user could not get from the label.
class NoticesSkeleton extends StatelessWidget {
  const NoticesSkeleton({super.key, this.rows = 5});

  final int rows;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    return Semantics(
      label: LocaleKeys.loading_semantics.tr(),
      liveRegion: true,
      child: ExcludeSemantics(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            spacing.lg,
            spacing.sm,
            spacing.lg,
            spacing.xl,
          ),
          child: Column(
            children: <Widget>[
              for (var i = 0; i < rows; i++) ...<Widget>[
                if (i > 0) SizedBox(height: spacing.sm),
                const _SkeletonRow(),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final spacing = context.spacing;
    final bar = scheme.surfaceContainerHighest;

    Widget block({double? width, required double height, double radius = 6}) =>
        Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: bar,
            borderRadius: BorderRadius.circular(radius),
          ),
        );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: EdgeInsets.all(spacing.lg),
        child: Row(
          children: <Widget>[
            block(width: 44, height: 44, radius: 12),
            SizedBox(width: spacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  block(height: 14),
                  SizedBox(height: spacing.sm),
                  FractionallySizedBox(
                    widthFactor: 0.5,
                    child: block(height: 10),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A centred icon, a headline, an optional line of text and an optional button.
/// The empty, caught-up and error views are all this.
class NoticesMessageView extends StatelessWidget {
  const NoticesMessageView({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.action,
    this.iconColor,
  });

  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = context.spacing;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(spacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ExcludeSemantics(
              child: Icon(
                icon,
                size: 56,
                color: iconColor ?? theme.colorScheme.primary,
              ),
            ),
            SizedBox(height: spacing.lg),
            Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (message != null) ...<Widget>[
              SizedBox(height: spacing.sm),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (action != null) ...<Widget>[
              SizedBox(height: spacing.xl),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
