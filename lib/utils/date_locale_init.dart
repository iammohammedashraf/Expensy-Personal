// lib/utils/date_locale_init.dart
import 'package:intl/date_symbol_data_local.dart';

import 'service_localizations.dart';

/// Loads intl's date symbols once, for every language the app ships.
///
/// Inside the widget tree the Material localizations delegate loads the
/// symbols for the language being drawn, so a date formatted on screen is
/// fine. Code with no tree to lean on - the Workmanager isolate, a
/// notification, an export, a bare test - has no delegate, and an Arabic date
/// there throws LocaleDataException instead of printing. So the app loads the
/// symbols itself, once, where it starts.
///
/// Deliberately not lazy inside the date helper: a formatter that quietly
/// loads its own data hides the next caller that needs it from every reader,
/// and pays an await the caller cannot see.
Future<void> initDateLocales() async {
  for (final code in ServiceLocalizations.supportedLanguageCodes) {
    await initializeDateFormatting(code);
  }
}
