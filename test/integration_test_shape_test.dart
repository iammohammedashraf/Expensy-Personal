// The device walk in integration_test/ is the one place the real app is driven
// end to end, and a test declared inside another test's body does not fail to
// parse: Dart accepts it, the analyzer stays quiet, and the only symptom is a
// red step twenty minutes into an emulator run, at "Can't call test() once
// tests have begun running", with the whole second test never running. That is
// how 167, 168 and 169 each shipped a step that failed while the app was fine.
// This reads the file and checks every test in it is declared at the top level
// of main(), so the mistake is caught by `flutter test` instead.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

class _Declaration {
  _Declaration(this.line, this.depth);

  final int line;
  final int depth;
}

/// Every `test(` and `testWidgets(` in [source], with the brace depth it sits
/// at. Strings and comments are skipped so braces in a message cannot move the
/// count; a quote inside an interpolation would end the string early, which
/// shows up as a wrong depth rather than as a quiet pass.
List<_Declaration> declarations(String source) {
  final found = <_Declaration>[];
  var depth = 0;
  var line = 1;
  var i = 0;
  String? delimiter;
  var raw = false;

  bool identifierAt(int at) =>
      at >= 0 && RegExp(r'[A-Za-z0-9_$]').hasMatch(source[at]);

  while (i < source.length) {
    final c = source[i];
    if (c == '\n') line++;

    if (delimiter != null) {
      if (!raw && c == r'\') {
        if (i + 1 < source.length && source[i + 1] == '\n') line++;
        i += 2;
        continue;
      }
      if (source.startsWith(delimiter, i)) {
        i += delimiter.length;
        delimiter = null;
        raw = false;
        continue;
      }
      i++;
      continue;
    }

    if (c == '/' && i + 1 < source.length && source[i + 1] == '/') {
      while (i < source.length && source[i] != '\n') {
        i++;
      }
      continue;
    }
    if (c == '/' && i + 1 < source.length && source[i + 1] == '*') {
      i += 2;
      while (i + 1 < source.length && !(source[i] == '*' && source[i + 1] == '/')) {
        if (source[i] == '\n') line++;
        i++;
      }
      i += 2;
      continue;
    }

    if (c == "'" || c == '"') {
      final q = c;
      delimiter = source.startsWith('$q$q$q', i) ? '$q$q$q' : q;
      raw = false;
      i += delimiter.length;
      continue;
    }

    if ((c == 'r' || c == 'R') &&
        i + 1 < source.length &&
        (source[i + 1] == "'" || source[i + 1] == '"') &&
        !identifierAt(i - 1)) {
      final q = source[i + 1];
      delimiter = source.startsWith('$q$q$q', i + 1) ? '$q$q$q' : q;
      raw = true;
      i += 1 + delimiter.length;
      continue;
    }

    if (c == '{') {
      depth++;
      i++;
      continue;
    }
    if (c == '}') {
      depth--;
      i++;
      continue;
    }

    for (final name in const ['testWidgets', 'test']) {
      if (!identifierAt(i - 1) && source.startsWith(name, i)) {
        final after = i + name.length;
        if (after < source.length && source[after] == '(') {
          found.add(_Declaration(line, depth));
          i = after;
          break;
        }
      }
    }
    i++;
  }
  return found;
}

void main() {
  test('every test in the device walk is declared at the top level of main()',
      () {
    final file = File('integration_test/app_flow_test.dart');
    expect(file.existsSync(), isTrue,
        reason: 'the device walk moved; point this check at its new path');

    final found = declarations(file.readAsStringSync());
    expect(found, isNotEmpty,
        reason: 'no test was found in the device walk at all, so this check '
            'read the wrong thing and proves nothing');

    final nested = found.where((d) => d.depth != 1).toList();
    expect(nested, isEmpty,
        reason: 'test declared inside another block, at line(s) '
            '${nested.map((d) => d.line).join(', ')}. A test written inside '
            'another test does not fail to parse or analyze; it throws '
            '"Can\'t call test() once tests have begun running" on the '
            'emulator and the inner test never runs. Close the test above it '
            'with its own }); first. If a test was deliberately put inside a '
            'group(), this check has to learn about group() before it can tell '
            'the two apart.');
  });
}
