// note: Two branches add keys to the same ARB sources in the same round, so a
// duplicated key is the one failure that would pass silently: jsonDecode keeps
// the last one, gen-l10n emits one getter, and the string that wins is whichever
// landed later. This test reads the files as text and fails on any repeat.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Top-level entries sit at two spaces; @-metadata and its nested placeholders
// are indented deeper, so anchoring on the two spaces keeps them out.
final _keyLine = RegExp(r'^  "([^"@][^"]*)"\s*:', multiLine: true);

void main() {
  final files = Directory('lib/l10n')
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.arb'))
      .toList()
    ..sort((a, b) => a.path.compareTo(b.path));

  test('there is at least one ARB file', () {
    expect(files, isNotEmpty);
  });

  for (final f in files) {
    test('${f.uri.pathSegments.last} has no duplicate keys', () {
      final text = f.readAsStringSync();
      final seen = <String, int>{};
      final dupes = <String>[];
      for (final m in _keyLine.allMatches(text)) {
        final key = m.group(1)!;
        final line = '\n'.allMatches(text.substring(0, m.start)).length + 1;
        if (seen.containsKey(key)) {
          dupes.add('$key (lines ${seen[key]} and $line)');
        } else {
          seen[key] = line;
        }
      }
      expect(dupes, isEmpty, reason: 'duplicate keys in ${f.path}');
    });

    test('${f.uri.pathSegments.last} parses as JSON', () {
      expect(() => jsonDecode(f.readAsStringSync()), returnsNormally);
    });
  }
}
