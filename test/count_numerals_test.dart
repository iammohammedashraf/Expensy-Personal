// Every count the app prints goes through Numerals.count, the same way every
// figure goes through formatAmount. This is the guard for the class of defect
// that let "16 أدوات مالية" sit beside "١٠٩,٩٧٩.٧٥ ج.م" on an Arabic screen: a
// count interpolated straight into a sentence.
//
// It reads the source rather than rendering, because the defect is a call site
// and there are ninety-odd of them; a render test would have to visit every
// screen to see the same thing.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The words a count travels under. Money never matches: it goes through
/// formatAmount or signedAmount, which are checked by their own sweep.
final RegExp _countish = RegExp(r'(count|Count|total|Total|days|Days|len|length)$');

final RegExp _l10nCall = RegExp(r'l10n\.(\w+)\(');

/// The arguments of a call, with nested brackets and strings respected.
String _arguments(String source, int openParen) {
  var depth = 0;
  var i = openParen;
  final out = StringBuffer();
  while (i < source.length) {
    final c = source[i];
    if (c == '(') depth++;
    if (c == ')') {
      depth--;
      if (depth == 0) return out.toString();
    }
    if (depth >= 1) out.write(c);
    i++;
  }
  return out.toString();
}

/// The call sites that print a count without going through Numerals.
List<String> offendersIn(String source, String name) {
  final found = <String>[];
  for (final m in _l10nCall.allMatches(source)) {
    final args = _arguments(source, m.end - 1);
    if (args.contains('Numerals.')) continue;
    // Money is out of this guard's scope and has its own sweep: a figure goes
    // through formatAmount or signedAmount, and the thing it formats is often
    // a total.
    if (args.contains('formatAmount(') || args.contains('signedAmount(')) {
      continue;
    }
    // A bare identifier or a member access ending in a count word, not the
    // result of a call: foo(count) is a count, foo(count + 1) is arithmetic on
    // one and is caught by the same rule.
    for (final tok in RegExp(r'\b([A-Za-z_]\w*(?:\.[A-Za-z_]\w*)*)\b')
        .allMatches(args)) {
      final base = tok.group(1)!.split('.').last;
      if (_countish.hasMatch(base)) {
        found.add('$name:${m.group(1)}(${args.trim()})');
        break;
      }
    }
  }
  return found;
}

void main() {
  test('the rule catches a count printed as a bare number', () {
    // If this stops failing to match, the guard below has gone quiet.
    expect(
        offendersIn("Text(l10n.someCount(items.length))", 'sample'), isNotEmpty);
    expect(
        offendersIn("Text(l10n.someCount(Numerals.count(items.length)))",
            'sample'),
        isEmpty);
    // A figure is not a count, even when the field it formats is a total.
    expect(
        offendersIn(
            "Text(l10n.someTotal(formatAmount(parts.total, cur)))", 'sample'),
        isEmpty);
    expect(offendersIn("Text(l10n.someTotal(parts.total))", 'sample'),
        isNotEmpty);
  });

  test('no count is printed as a bare number', () {
    final offenders = <String>[];
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      if (entity.path.contains('app_localizations')) continue;
      offenders.addAll(
          offendersIn(entity.readAsStringSync(), entity.path));
    }
    expect(offenders, isEmpty,
        reason: 'A count reaches the screen without Numerals.count, so an '
            'Arabic build prints it in the other numeral set:\n'
            '${offenders.join('\n')}');
  });
}
