import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'api_debug_controls.g.dart';

/// The debug switch of the mock API (D-03), as the debug panel sees it.
///
/// This is the seam that lets the screen flip the switch without importing the
/// data layer. Each flag fires once on the next matching request and then turns
/// itself off.
abstract interface class ApiDebugControls {
  /// The next load fails with a server error.
  bool get failNextLoad;
  set failNextLoad(bool value);

  /// The next save fails with a server error.
  bool get failNextSave;
  set failNextSave(bool value);

  /// The next load answers with no notices.
  bool get emptyNextLoad;
  set emptyNextLoad(bool value);
}

/// The debug controls, or null when there are none.
///
/// `main.dart` overrides it in debug builds only. A release build leaves it
/// null, so the debug panel does not exist there.
@Riverpod(keepAlive: true)
ApiDebugControls? apiDebugControls(Ref ref) => null;
