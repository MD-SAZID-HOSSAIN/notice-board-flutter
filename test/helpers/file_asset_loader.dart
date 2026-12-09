import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';

/// Reads the translation JSON straight from the project folder.
///
/// Widget tests run in fake time, and the default loader reads through
/// `rootBundle`, whose real I/O does not finish reliably across several tests
/// in one file. Reading the file synchronously keeps each test deterministic.
/// That the files are really bundled as assets is checked separately in
/// `test/l10n/translations_test.dart`.
class FileAssetLoader extends AssetLoader {
  const FileAssetLoader();

  @override
  Future<Map<String, dynamic>?> load(String path, Locale locale) async {
    final file = File('$path/${locale.languageCode}.json');
    return json.decode(file.readAsStringSync()) as Map<String, dynamic>;
  }
}
