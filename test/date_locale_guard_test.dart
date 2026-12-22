// Two rules about dates, both of them about code that runs with no widget tree
// to lean on:
//
// 1. The app's date symbols are loaded in one place, where the app starts.
//    A formatter that loads them lazily hides the need from the next caller.
// 2. A service that formats a date names the locale it wants. Off the tree
//    there is no delegate to supply one, so "whatever the ambient locale is"
//    is not a decision anybody made.
//
// It reads the source rather than rendering, for the same reason the count
// guard does: the defect is a call site, and the call sites are spread across
// a dozen files.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

import 'package:expensy/utils/date_locale_init.dart';
import 'package:expensy/utils/numerals.dart';
import 'package:expensy/utils/service_localizations.dart';

/// [source] with its comments removed: a comment that names a call is not a
/// call, and the note in numerals.dart deliberately names this one.
String _code(String source) {
  var out = source.replaceAll(RegExp(r'/\*[\s\S]*?\*/'), '');
  out = out.replaceAll(RegExp(r'//[^\n]*'), '');
  return out;
}

/// A date formatter built with a pattern but no locale, anywhere in [source].
List<String> _formattersWithoutLocale(String source, String name) {
  final found = <String>[];
  for (final ctor in [RegExp(r'\bDateFormat\('), RegExp(r'\bAppDate\(')]) {
    for (final m in ctor.allMatches(source)) {
      // The arguments of the call, strings respected.
      var depth = 0;
      var i = m.end - 1;
      final args = StringBuffer();
      while (i < source.length) {
        final c = source[i];
        if (c == '(') depth++;
        if (c == ')') {
          depth--;
          if (depth == 0) break;
        }
        if (depth >= 1) args.write(c);
        i++;
      }
      // A formatter with a locale names it as a second argument. Patterns are
      // literals with no comma of their own, so a comma means a second one.
      if (!args.toString().contains(',')) found.add('$name: ${m.group(0)}${args.toString()})');
    }
  }
  return found;
}

void main() {
  test('the rule catches a formatter built without a locale', () {
    // If this stops matching, the guard below has gone quiet and is worth
    // nothing.
    expect(
      _formattersWithoutLocale(
          "final d = DateFormat('d MMM yyyy').format(x);", 'sample'),
      isNotEmpty,
    );
    expect(
      _formattersWithoutLocale(
          "final d = AppDate('d MMM yyyy', 'ar').format(x);", 'sample'),
      isEmpty,
    );
  });

  test('a comment that names the call is not a call', () {
    expect(_code('// initializeDateFormatting is called at startup').contains(
        'initializeDateFormatting'), isFalse);
    expect(_code('/* initializeDateFormatting */ void f() {}').contains(
        'initializeDateFormatting'), isFalse);
    expect(_code("await initializeDateFormatting('ar');").contains(
        'initializeDateFormatting'), isTrue);
  });

  test('the date symbols are loaded only where the app starts', () {
    final offenders = <String>[];
    for (final f in Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))) {
      if (f.path.endsWith('utils/date_locale_init.dart')) continue;
      if (_code(f.readAsStringSync()).contains('initializeDateFormatting')) {
        offenders.add(f.path);
      }
    }
    expect(offenders, isEmpty,
        reason: 'initializeDateFormatting belongs in date_locale_init.dart, '
            'which the app calls once at startup');
  });

  test('a service names the locale it formats a date in', () {
    final offenders = <String>[];
    for (final f in Directory('lib/services')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))) {
      offenders.addAll(
          _formattersWithoutLocale(_code(f.readAsStringSync()), f.path));
    }
    expect(offenders, isEmpty,
        reason: 'a service has no widget tree: it must pass its locale');
  });

  test('an Arabic date formats with no widget tree to supply the symbols',
      () async {
    // The case the guard exists for: the Workmanager isolate and a bare test
    // both start with no localizations delegate.
    await initDateLocales();
    ServiceLocalizations.setLanguageCode('ar');

    final march = DateTime(2026, 3, 1);
    final date = AppDate('d MMM yyyy').format(march);
    expect(date, contains('مارس'));
    expect(DateFormat('d MMM yyyy', 'ar').format(march), contains('مارس'));

    ServiceLocalizations.setLanguageCode('en');
  });
}
