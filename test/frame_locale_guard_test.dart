// A frame is evidence only if it was drawn the way the app draws it. The app
// sets its interface language at launch, and the date formatters read that
// language, so a harness that set only the numeral style drew Arabic-Indic
// digits around an English month - "٢٦ Dec ٢٦" - and handed the reader a
// defect that was in the harness. One helper sets both; this test keeps it the
// only way in, so the next harness cannot quietly go back to half a locale.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The one file allowed to touch the numeral set directly.
const _helper = 'test/support/frame_locale.dart';

void main() {
  test('every harness sets the language with the digits', () {
    final offenders = <String>[];
    for (final f in Directory('test')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))) {
      final path = f.path.replaceAll('\\', '/');
      if (path == _helper || path.endsWith('frame_locale_guard_test.dart')) {
        continue;
      }
      final src = f.readAsStringSync();
      if (src.contains('Numerals.setArabicIndic(')) offenders.add(path);
    }
    expect(
      offenders,
      isEmpty,
      reason: 'these harnesses set the digits without the language; call '
          'useFrameLocale / clearFrameLocale from $_helper instead:\n'
          '${offenders.join('\n')}',
    );
  });
}
