// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_read_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Marks notices read and keeps the read state this app has added on top of the
/// list the server sent (see [ReadOverlay]).
///
/// Every method changes the overlay first, so the screen shows the notice as
/// read at once, and then runs the save. A failure takes back only what that
/// save changed. A save never shows an error: the screen reads
/// [ReadOverlay.failed] and says "Couldn't mark as read" in its own words.

@ProviderFor(NoticeReadController)
final noticeReadControllerProvider = NoticeReadControllerProvider._();

/// Marks notices read and keeps the read state this app has added on top of the
/// list the server sent (see [ReadOverlay]).
///
/// Every method changes the overlay first, so the screen shows the notice as
/// read at once, and then runs the save. A failure takes back only what that
/// save changed. A save never shows an error: the screen reads
/// [ReadOverlay.failed] and says "Couldn't mark as read" in its own words.
final class NoticeReadControllerProvider
    extends $NotifierProvider<NoticeReadController, ReadOverlay> {
  /// Marks notices read and keeps the read state this app has added on top of the
  /// list the server sent (see [ReadOverlay]).
  ///
  /// Every method changes the overlay first, so the screen shows the notice as
  /// read at once, and then runs the save. A failure takes back only what that
  /// save changed. A save never shows an error: the screen reads
  /// [ReadOverlay.failed] and says "Couldn't mark as read" in its own words.
  NoticeReadControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeReadControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeReadControllerHash();

  @$internal
  @override
  NoticeReadController create() => NoticeReadController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReadOverlay value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReadOverlay>(value),
    );
  }
}

String _$noticeReadControllerHash() =>
    r'e35ba65409ff57f6ff26dc238404871420034563';

/// Marks notices read and keeps the read state this app has added on top of the
/// list the server sent (see [ReadOverlay]).
///
/// Every method changes the overlay first, so the screen shows the notice as
/// read at once, and then runs the save. A failure takes back only what that
/// save changed. A save never shows an error: the screen reads
/// [ReadOverlay.failed] and says "Couldn't mark as read" in its own words.

abstract class _$NoticeReadController extends $Notifier<ReadOverlay> {
  ReadOverlay build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ReadOverlay, ReadOverlay>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ReadOverlay, ReadOverlay>,
              ReadOverlay,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The list the screen shows: what the server sent, with every notice this app
/// has marked read (or is marking) shown as read. Null until the first load.

@ProviderFor(displayedNotices)
final displayedNoticesProvider = DisplayedNoticesProvider._();

/// The list the screen shows: what the server sent, with every notice this app
/// has marked read (or is marking) shown as read. Null until the first load.

final class DisplayedNoticesProvider
    extends
        $FunctionalProvider<
          NoticesSnapshot?,
          NoticesSnapshot?,
          NoticesSnapshot?
        >
    with $Provider<NoticesSnapshot?> {
  /// The list the screen shows: what the server sent, with every notice this app
  /// has marked read (or is marking) shown as read. Null until the first load.
  DisplayedNoticesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'displayedNoticesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$displayedNoticesHash();

  @$internal
  @override
  $ProviderElement<NoticesSnapshot?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  NoticesSnapshot? create(Ref ref) {
    return displayedNotices(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticesSnapshot? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticesSnapshot?>(value),
    );
  }
}

String _$displayedNoticesHash() => r'245db8fdf51d963e5993b76b24c6ffcae1d45b2d';
