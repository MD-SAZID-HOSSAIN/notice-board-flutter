import 'package:shared_preferences/shared_preferences.dart';

/// Where the mock API keeps read flags so they survive an app restart (D-11).
abstract interface class ReadStateStore {
  /// The ids saved earlier; empty on a fresh install.
  Future<Set<String>> load();

  /// Replaces the saved ids with [readIds].
  Future<void> save(Set<String> readIds);
}

/// [ReadStateStore] on `shared_preferences`: one string list of read ids.
class SharedPreferencesReadStateStore implements ReadStateStore {
  const SharedPreferencesReadStateStore(this._preferences);

  static const String key = 'read_notice_ids';

  final SharedPreferences _preferences;

  @override
  Future<Set<String>> load() async =>
      Set<String>.of(_preferences.getStringList(key) ?? const <String>[]);

  @override
  Future<void> save(Set<String> readIds) async {
    final saved = await _preferences.setStringList(
      key,
      readIds.toList()..sort(),
    );
    if (!saved) {
      throw StateError('Could not save the read notices to local storage.');
    }
  }
}
