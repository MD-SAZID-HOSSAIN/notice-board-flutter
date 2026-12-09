// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notices_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The notices on screen.
///
/// The first load is the provider's own build, so it starts as loading with no
/// data and ends as data or as an error. A refresh is different: the list stays
/// on screen while it runs, and when it fails the old list stays and the state
/// carries the error next to it (`hasValue` and `hasError` are both true), so the
/// screen can show a snackbar instead of replacing the list with an error page.

@ProviderFor(NoticesController)
final noticesControllerProvider = NoticesControllerProvider._();

/// The notices on screen.
///
/// The first load is the provider's own build, so it starts as loading with no
/// data and ends as data or as an error. A refresh is different: the list stays
/// on screen while it runs, and when it fails the old list stays and the state
/// carries the error next to it (`hasValue` and `hasError` are both true), so the
/// screen can show a snackbar instead of replacing the list with an error page.
final class NoticesControllerProvider
    extends $AsyncNotifierProvider<NoticesController, NoticesSnapshot> {
  /// The notices on screen.
  ///
  /// The first load is the provider's own build, so it starts as loading with no
  /// data and ends as data or as an error. A refresh is different: the list stays
  /// on screen while it runs, and when it fails the old list stays and the state
  /// carries the error next to it (`hasValue` and `hasError` are both true), so the
  /// screen can show a snackbar instead of replacing the list with an error page.
  NoticesControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticesControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesControllerHash();

  @$internal
  @override
  NoticesController create() => NoticesController();
}

String _$noticesControllerHash() => r'33f7f044ea90092d3053e59b4acfbc46f1bf9688';

/// The notices on screen.
///
/// The first load is the provider's own build, so it starts as loading with no
/// data and ends as data or as an error. A refresh is different: the list stays
/// on screen while it runs, and when it fails the old list stays and the state
/// carries the error next to it (`hasValue` and `hasError` are both true), so the
/// screen can show a snackbar instead of replacing the list with an error page.

abstract class _$NoticesController extends $AsyncNotifier<NoticesSnapshot> {
  FutureOr<NoticesSnapshot> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<NoticesSnapshot>, NoticesSnapshot>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<NoticesSnapshot>, NoticesSnapshot>,
              AsyncValue<NoticesSnapshot>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The filter chip that is selected.

@ProviderFor(SelectedNoticeFilter)
final selectedNoticeFilterProvider = SelectedNoticeFilterProvider._();

/// The filter chip that is selected.
final class SelectedNoticeFilterProvider
    extends $NotifierProvider<SelectedNoticeFilter, NoticeFilter> {
  /// The filter chip that is selected.
  SelectedNoticeFilterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectedNoticeFilterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectedNoticeFilterHash();

  @$internal
  @override
  SelectedNoticeFilter create() => SelectedNoticeFilter();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticeFilter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticeFilter>(value),
    );
  }
}

String _$selectedNoticeFilterHash() =>
    r'59923d41169f4c8469174ca3380cf37c3d3a4644';

/// The filter chip that is selected.

abstract class _$SelectedNoticeFilter extends $Notifier<NoticeFilter> {
  NoticeFilter build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<NoticeFilter, NoticeFilter>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<NoticeFilter, NoticeFilter>,
              NoticeFilter,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The id of the card that is open, or null. At most one card is open.

@ProviderFor(OpenNoticeId)
final openNoticeIdProvider = OpenNoticeIdProvider._();

/// The id of the card that is open, or null. At most one card is open.
final class OpenNoticeIdProvider
    extends $NotifierProvider<OpenNoticeId, String?> {
  /// The id of the card that is open, or null. At most one card is open.
  OpenNoticeIdProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'openNoticeIdProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$openNoticeIdHash();

  @$internal
  @override
  OpenNoticeId create() => OpenNoticeId();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$openNoticeIdHash() => r'16264033c246ae80ef4292290143d05b74e1725b';

/// The id of the card that is open, or null. At most one card is open.

abstract class _$OpenNoticeId extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String?, String?>,
              String?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
