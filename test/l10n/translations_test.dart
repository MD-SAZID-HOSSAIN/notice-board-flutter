import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// The plural forms easy_localization looks for under a plural key.
const _pluralForms = <String>{'zero', 'one', 'two', 'few', 'many', 'other'};

/// A map whose keys are all plural forms is one string with variants, not a group.
bool _isPlural(Map<String, dynamic> map) =>
    map.isNotEmpty && map.keys.every(_pluralForms.contains);

/// All leaf keys of a nested JSON map, as dotted paths (`notices.title`).
/// A plural (`filter.unread_count`) is one leaf, as in the generated keys.
Set<String> _leafKeys(Map<String, dynamic> map, [String prefix = '']) {
  final keys = <String>{};
  map.forEach((key, value) {
    final path = prefix.isEmpty ? key : '$prefix.$key';
    if (value is Map<String, dynamic> && !_isPlural(value)) {
      keys.addAll(_leafKeys(value, path));
    } else {
      keys.add(path);
    }
  });
  return keys;
}

/// Every string of the file, with plural variants as `path.one`, `path.other`.
Map<String, String> _strings(Map<String, dynamic> map, [String prefix = '']) {
  final strings = <String, String>{};
  map.forEach((key, value) {
    final path = prefix.isEmpty ? key : '$prefix.$key';
    if (value is Map<String, dynamic>) {
      strings.addAll(_strings(value, path));
    } else {
      strings[path] = value as String;
    }
  });
  return strings;
}

/// Every leaf key plus each group above it (`notices`, `notices.title`).
Set<String> _keysWithGroups(Set<String> leaves) {
  final all = <String>{};
  for (final leaf in leaves) {
    final parts = leaf.split('.');
    for (var i = 1; i <= parts.length; i++) {
      all.add(parts.take(i).join('.'));
    }
  }
  return all;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<Map<String, dynamic>> bundled(String code) async {
    final text = await rootBundle.loadString('assets/translations/$code.json');
    return json.decode(text) as Map<String, dynamic>;
  }

  test(
    'both translation files are declared as assets in pubspec.yaml',
    () async {
      // Reading through rootBundle proves the asset declaration, not just the file.
      expect(await bundled('en'), isNotEmpty);
      expect(await bundled('bn'), isA<Map<String, dynamic>>());
    },
  );

  test('no string is empty, in either language', () async {
    for (final code in <String>['en', 'bn']) {
      final strings = _strings(await bundled(code));
      expect(strings, isNotEmpty, reason: code);
      strings.forEach((key, text) {
        expect(text.trim(), isNotEmpty, reason: '$code $key');
      });
    }
  });

  test('English and Bangla have exactly the same keys', () async {
    final en = _strings(await bundled('en')).keys.toSet();
    final bn = _strings(await bundled('bn')).keys.toSet();
    expect(
      bn,
      en,
      reason:
          'only in English: ${en.difference(bn)}; only in Bangla: ${bn.difference(en)}',
    );
  });

  test('both languages use the same {placeholders} in every string', () async {
    final en = _strings(await bundled('en'));
    final bn = _strings(await bundled('bn'));
    Set<String> placeholders(String text) =>
        RegExp(r'\{\w*\}').allMatches(text).map((m) => m.group(0)!).toSet();

    for (final key in en.keys) {
      expect(placeholders(bn[key]!), placeholders(en[key]!), reason: key);
    }
  });

  test('Bangla words are Bangla, except the language name', () async {
    final bn = _strings(await bundled('bn'));
    final banglaLetter = RegExp(r'[\u0980-\u09FF]');
    final placeholder = RegExp(r'\{\w*\}');
    bn.forEach((key, text) {
      if (key == 'language.label') {
        expect(text, 'English', reason: 'names the language to switch to');
        return;
      }
      // A string made only of placeholders and separators ("{date}, {time}")
      // has no words to translate.
      final words = text
          .replaceAll(placeholder, '')
          .replaceAll(RegExp(r'[\s,·]'), '');
      if (words.isEmpty) return;
      expect(text, contains(banglaLetter), reason: key);
    });
  });

  test('lib/l10n/locale_keys.g.dart is in step with en.json', () async {
    final expected = _keysWithGroups(_leafKeys(await bundled('en')));
    final generated = File('lib/l10n/locale_keys.g.dart').readAsStringSync();
    final actual = RegExp(r"static const \w+ = '([^']+)';")
        .allMatches(generated)
        .map((m) => m.group(1)!)
        .toSet();

    expect(
      actual,
      expected,
      reason:
          'Regenerate: dart run easy_localization:generate -S assets/translations '
          '-s en.json -f keys -o locale_keys.g.dart -O lib/l10n',
    );
  });
}
