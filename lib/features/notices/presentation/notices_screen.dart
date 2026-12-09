import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_board/app/theme/app_spacing.dart';
import 'package:notice_board/features/notices/domain/notice_filter.dart';
import 'package:notice_board/features/notices/domain/notices_exception.dart';
import 'package:notice_board/features/notices/domain/notices_snapshot.dart';
import 'package:notice_board/features/notices/presentation/notice_read_controller.dart';
import 'package:notice_board/features/notices/presentation/notices_controller.dart';
import 'package:notice_board/features/notices/presentation/widgets/notice_card.dart';
import 'package:notice_board/features/notices/presentation/widgets/notice_filter_chips.dart';
import 'package:notice_board/features/notices/presentation/widgets/notices_header.dart';
import 'package:notice_board/features/notices/presentation/widgets/notices_states.dart';
import 'package:notice_board/l10n/locale_keys.g.dart';

/// The one screen of the app.
///
/// Everything sits in one scroll view, so at large text sizes the header and
/// chips scroll away instead of crowding out the list.
class NoticesScreen extends ConsumerStatefulWidget {
  const NoticesScreen({super.key});

  @override
  ConsumerState<NoticesScreen> createState() => _NoticesScreenState();
}

class _NoticesScreenState extends ConsumerState<NoticesScreen> {
  final GlobalKey<RefreshIndicatorState> _refreshKey =
      GlobalKey<RefreshIndicatorState>();

  /// The "Couldn't mark as read" snackbar while it is on screen, so it can be
  /// taken away when nothing is failed any more without touching another one.
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason>? _saveSnackBar;
  bool _saveSnackBarSaysMany = false;

  @override
  Widget build(BuildContext context) {
    // A refresh that fails keeps the list and says so in a snackbar. The first
    // load that fails has no list to keep, so it gets the error view instead.
    ref.listen(noticesControllerProvider, (previous, next) {
      if (next.hasError && next.hasValue && !next.isLoading) {
        _showRefreshFailed();
      }
    });

    // One snackbar for every failed save, with one Retry (D-13).
    ref.listen(noticeReadControllerProvider, (previous, next) {
      final before = previous?.failed ?? const <String>{};
      final after = next.failed;
      if (after.isEmpty) {
        _saveSnackBar?.close();
        _saveSnackBar = null;
        return;
      }
      final many = next.bulkFailed || after.length > 1;
      final grew = !before.containsAll(after);
      // A snackbar is already up for a list that only got shorter. It is
      // replaced only if its wording (one notice or several) is now wrong.
      if (grew || (before != after && many != _saveSnackBarSaysMany)) {
        _showSaveFailed(many: many);
      }
    });

    final notices = ref.watch(noticesControllerProvider);
    final snapshot = ref.watch(displayedNoticesProvider);

    return Scaffold(
      body: SafeArea(
        child: snapshot == null
            ? _firstLoad(notices)
            : RefreshIndicator(
                key: _refreshKey,
                onRefresh: ref.read(noticesControllerProvider.notifier).refresh,
                child: _list(snapshot),
              ),
      ),
    );
  }

  /// Nothing to show yet: skeletons while loading, the error view if it failed.
  Widget _firstLoad(AsyncValue<NoticesSnapshot> notices) {
    return CustomScrollView(
      slivers: <Widget>[
        const SliverToBoxAdapter(child: NoticesHeader()),
        if (notices.isLoading)
          const SliverToBoxAdapter(child: NoticesSkeleton())
        else
          SliverFillRemaining(
            hasScrollBody: false,
            child: NoticesMessageView(
              icon: Icons.warning_amber_rounded,
              iconColor: Theme.of(context).colorScheme.error,
              title: LocaleKeys.error_title.tr(),
              message: _isOffline(notices.error)
                  ? LocaleKeys.error_message.tr()
                  : LocaleKeys.error_message_other.tr(),
              action: FilledButton(
                onPressed: () => ref.invalidate(noticesControllerProvider),
                child: Text(LocaleKeys.error_retry.tr()),
              ),
            ),
          ),
      ],
    );
  }

  /// The list, with its header and chips, or the empty and caught-up views.
  Widget _list(NoticesSnapshot snapshot) {
    final filter = ref.watch(selectedNoticeFilterProvider);
    final openId = ref.watch(openNoticeIdProvider);
    final spacing = context.spacing;
    final read = ref.read(noticeReadControllerProvider.notifier);

    // Mark all read has something to do while a notice is unread, and only one
    // can run at a time.
    final canMarkAll =
        unreadCount(snapshot.notices) > 0 &&
        !ref.watch(noticeReadControllerProvider).bulkInFlight;

    final visible = filter.apply(snapshot.notices, openId: openId);

    return CustomScrollView(
      // Pull to refresh must work even when the content is shorter than the
      // screen, as it is in the empty and caught-up views.
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: <Widget>[
        SliverToBoxAdapter(
          child: NoticesHeader(
            onMarkAllRead: canMarkAll ? read.markAllRead : null,
          ),
        ),
        if (snapshot.notices.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: NoticesMessageView(
              icon: Icons.inbox_outlined,
              title: LocaleKeys.empty_title.tr(),
              message: LocaleKeys.empty_message.tr(),
            ),
          )
        else ...<Widget>[
          SliverToBoxAdapter(
            child: NoticeFilterChips(
              selected: filter,
              unreadCount: unreadCount(snapshot.notices),
              onSelected: ref
                  .read(selectedNoticeFilterProvider.notifier)
                  .select,
            ),
          ),
          if (visible.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              // Unread with nothing unread is good news. A subject with no
              // notices is just empty.
              child: filter == NoticeFilter.unread
                  ? NoticesMessageView(
                      icon: Icons.check_circle_outline,
                      title: LocaleKeys.caught_up_title.tr(),
                      message: LocaleKeys.caught_up_message.tr(),
                    )
                  : NoticesMessageView(
                      icon: Icons.inbox_outlined,
                      title: LocaleKeys.empty_title.tr(),
                      message: LocaleKeys.empty_message.tr(),
                    ),
            )
          else
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                spacing.lg,
                spacing.sm,
                spacing.lg,
                spacing.xl,
              ),
              sliver: SliverList.separated(
                itemCount: visible.length,
                separatorBuilder: (context, index) =>
                    SizedBox(height: spacing.sm),
                itemBuilder: (context, index) {
                  final notice = visible[index];
                  return NoticeCard(
                    key: ValueKey<String>(notice.id),
                    notice: notice,
                    serverTime: snapshot.serverTime,
                    isOpen: notice.id == openId,
                    onToggle: () {
                      // Opening marks the notice read at once. Closing does
                      // nothing more.
                      final opening = notice.id != openId;
                      ref.read(openNoticeIdProvider.notifier).toggle(notice.id);
                      if (opening) read.markOpened(notice.id);
                    },
                  );
                },
              ),
            ),
        ],
      ],
    );
  }

  void _showSaveFailed({required bool many}) {
    _saveSnackBarSaysMany = many;
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    final controller = messenger.showSnackBar(
      SnackBar(
        content: Text(
          many
              ? LocaleKeys.save_failed_message_many.tr()
              : LocaleKeys.save_failed_message.tr(),
        ),
        // It stays until Retry, until it is closed, or until nothing is
        // failed any more: nothing is lost when it goes, because opening a
        // card or Mark all read tries again.
        persist: true,
        showCloseIcon: true,
        action: SnackBarAction(
          label: LocaleKeys.save_failed_retry.tr(),
          onPressed: ref.read(noticeReadControllerProvider.notifier).retry,
        ),
      ),
    );
    _saveSnackBar = controller;
    // However it goes (its close icon, Retry, another snackbar taking its
    // place), forget it. A controller's close() hides whichever snackbar is
    // current and asserts that it is this one, so it must not be called on one
    // that is already gone.
    controller.closed.then((_) {
      if (identical(_saveSnackBar, controller)) _saveSnackBar = null;
    });
  }

  void _showRefreshFailed() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(LocaleKeys.error_title.tr()),
          action: SnackBarAction(
            label: LocaleKeys.error_retry.tr(),
            // Runs the same refresh, with the same pull spinner.
            onPressed: () => _refreshKey.currentState?.show(),
          ),
        ),
      );
  }

  bool _isOffline(Object? error) =>
      error is NoticesException && error.kind == NoticesFailureKind.offline;
}
