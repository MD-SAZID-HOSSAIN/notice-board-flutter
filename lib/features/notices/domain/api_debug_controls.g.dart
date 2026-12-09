// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'api_debug_controls.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The debug controls, or null when there are none.
///
/// `main.dart` overrides it in debug builds only. A release build leaves it
/// null, so the debug panel does not exist there.

@ProviderFor(apiDebugControls)
final apiDebugControlsProvider = ApiDebugControlsProvider._();

/// The debug controls, or null when there are none.
///
/// `main.dart` overrides it in debug builds only. A release build leaves it
/// null, so the debug panel does not exist there.

final class ApiDebugControlsProvider
    extends
        $FunctionalProvider<
          ApiDebugControls?,
          ApiDebugControls?,
          ApiDebugControls?
        >
    with $Provider<ApiDebugControls?> {
  /// The debug controls, or null when there are none.
  ///
  /// `main.dart` overrides it in debug builds only. A release build leaves it
  /// null, so the debug panel does not exist there.
  ApiDebugControlsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'apiDebugControlsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$apiDebugControlsHash();

  @$internal
  @override
  $ProviderElement<ApiDebugControls?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ApiDebugControls? create(Ref ref) {
    return apiDebugControls(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ApiDebugControls? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ApiDebugControls?>(value),
    );
  }
}

String _$apiDebugControlsHash() => r'8bfe9cf9c315a41ff9f6f535cbabd6a78a55dbbb';
