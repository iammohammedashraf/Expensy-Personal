// A key inserted between another key and its `@` metadata detaches that
// metadata from the string it describes. It still parses, gen-l10n still runs,
// and nothing fails: the description and the placeholders simply stop
// belonging to the string they were written for.
//
// Four keys had landed that way - outlook_leftOutAll, gam3ya_noAccount,
// version_stateUnknown and home_netUnchangedAllTime - which is why this guard
// exists rather than a note in a review.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const List<String> _files = ['lib/l10n/app_en.arb', 'lib/l10n/app_ar.arb'];

/// The top-level keys of an ARB file, in file order, as `key` or `@key`.
List<String> _topLevelKeys(String source) {
  final keys = <String>[];
  final re = RegExp(r'^  "(@?[A-Za-z0-9_]+)":', multiLine: true);
  for (final m in re.allMatches(source)) {
    keys.add(m.group(1)!);
  }
  return keys;
}

void main() {
  for (final path in _files) {
    group(path, () {
      late String source;
      late List<String> keys;

      setUpAll(() {
        source = File(path).readAsStringSync();
        keys = _topLevelKeys(source);
      });

      test('parses as one JSON object', () {
        expect(() => jsonDecode(source), returnsNormally);
      });

      test('every metadata block sits directly under its own key', () {
        final detached = <String>[];
        for (var i = 1; i < keys.length; i++) {
          final key = keys[i];
          if (!key.startsWith('@')) continue;
          final owner = key.substring(1);
          if (keys[i - 1] != owner) {
            detached.add('"$key" follows "${keys[i - 1]}", not "$owner"');
          }
        }
        expect(detached, isEmpty,
            reason: 'a key was inserted between a string and its metadata:\n'
                '${detached.join('\n')}');
      });

      test('no key is declared twice', () {
        final seen = <String>{};
        final dupes = <String>{};
        for (final key in keys) {
          if (key.startsWith('@')) continue;
          if (!seen.add(key)) dupes.add(key);
        }
        expect(dupes, isEmpty, reason: 'duplicate keys: ${dupes.join(', ')}');
      });
    });
  }
}
