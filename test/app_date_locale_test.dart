// Does the app's own date helper spell its months in Arabic once the app is in
// Arabic? This is the question behind the certificates frames: if AppDate is
// right, the Latin month in that frame came from the test's own setup and not
// from the app, and the ninety-odd screens that use AppDate need no sweep.
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:expensy/theme/ember.dart';
import 'package:expensy/utils/numerals.dart';
import 'package:expensy/utils/service_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('AppDate spells the month in the language the app is in', () async {
    // The app gets these symbols from the Material localizations delegate when
    // it builds; a bare test has to ask for them itself.
    await initializeDateFormatting('ar');
    await initializeDateFormatting('en');

    final march = DateTime(2026, 3, 1);

    ServiceLocalizations.setLanguageCode('en');
    expect(AppDate('d MMM yyyy').format(march), '1 Mar 2026');

    ServiceLocalizations.setLanguageCode('ar');
    final arabic = AppDate('d MMM yyyy').format(march);
    expect(arabic, contains('مارس'));
    expect(arabic, isNot(contains('Mar')));

    // The explicit helper the certificates screens use has to agree with the
    // app's own date helper, digit set and all - including Arabic-Indic
    // digits, which is what an Arabic build writes.
    expect(emberDateLong(march, 'ar'), arabic);

    ServiceLocalizations.setLanguageCode('en');
    expect(emberDateLong(march, 'en'), AppDate('d MMM yyyy').format(march));
    expect(emberDateLong(march, 'en'), '1 Mar 2026');

    ServiceLocalizations.setLanguageCode('en');
  });
}
