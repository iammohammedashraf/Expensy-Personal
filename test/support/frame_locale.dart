// A frame harness has to draw the app's own defaults, and the app sets the
// interface language at startup, not only the numeral style. A harness that
// sets the digits but not the language produced a date as Arabic-Indic digits
// around an English month - "٢ Dec ٢٦" - which reads as a defect in the app
// when it is a defect in the harness.
import 'package:expensy/utils/numerals.dart';
import 'package:expensy/utils/service_localizations.dart';

/// Puts the app's language where the formatters read it, then the digits.
///
/// [arabicDigits] defaults to the language itself: an Arabic frame draws
/// Arabic-Indic digits unless the case is about the 123 setting.
void useFrameLocale(String languageCode, {bool? arabicDigits}) {
  ServiceLocalizations.setLanguageCode(languageCode);
  Numerals.setLanguageCode(languageCode);
  Numerals.setArabicIndic(
      arabicDigits ?? languageCode.toLowerCase().startsWith('ar'));
}

/// Puts both back, so one test's locale cannot leak into the next.
void clearFrameLocale() {
  ServiceLocalizations.setLanguageCode('en');
  Numerals.setLanguageCode('en');
  Numerals.setArabicIndic(false);
}
