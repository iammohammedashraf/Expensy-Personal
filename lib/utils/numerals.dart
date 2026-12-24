import 'package:intl/intl.dart';

/// Which numeral set the app writes, as the display setting names it.
enum NumeralStyle { auto, latin }

/// The one place a number becomes text.
///
/// Every figure the app shows goes through here, and the numeral set is
/// chosen once, by the app's language: Arabic writes Arabic-Indic digits
/// (٠١٢٣٤٥٦٧٨٩), every other language writes Latin digits. The separators are
/// the ordinary comma and dot in both, because those are the ones a keyboard
/// produces and the ones a reader can tell apart at a glance: ٤٩,٦٧٦.١٠.
///
/// What never comes through here: an identifier. An account number, a card
/// number, a reference, anything a person typed into a field and might read
/// back character by character, stays Latin in every language, because those
/// are read and re-typed rather than counted.
///
/// The language is the default, not the last word. A display setting unifies
/// every figure to Western 123 whatever the interface language is (ruled on
/// Dec 22, 2026, D-002). It feeds this class as a second input, so this stays
/// the one layer that picks the set: [setStyle] sits above [setLanguageCode],
/// and nothing else in the app decides which digits a figure is written in.
class Numerals {
  Numerals._();

  static bool _arabicIndic = false;

  /// The display setting: [NumeralStyle.auto] lets the language decide,
  /// [NumeralStyle.latin] writes 123 everywhere whatever the language is.
  static NumeralStyle _style = NumeralStyle.auto;

  /// Whether the language the app is drawing in is Arabic.
  static bool _languageArabic = false;

  /// The interface language itself, for a formatter that was given no locale.
  static String? _languageCode;

  /// A value a test or a fixture pinned through [setArabicIndic]. The next
  /// [setLanguageCode] clears it, exactly as it always did.
  static bool? _forced;

  /// Whether the app is writing Arabic-Indic numerals right now.
  static bool get arabicIndic => _arabicIndic;

  /// The interface language last handed to [setLanguageCode], so a date built
  /// without one is written in the screen's words rather than in whatever the
  /// process-wide `Intl.defaultLocale` happens to be.
  static String? get languageCode => _languageCode;

  /// The setting in force, for a screen that has to draw which one is picked.
  static NumeralStyle get style => _style;

  static void _recompute() {
    _arabicIndic = _forced ?? (_style == NumeralStyle.auto && _languageArabic);
  }

  static const List<String> _eastern = [
    '٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩',
  ];

  /// The separators, the same in both numeral sets: an ordinary comma between
  /// thousands and an ordinary dot before the decimals. The Arabic-specific
  /// marks U+066C and U+066B were tried and dropped - they are small, they
  /// misread, and the keyboard in his hand produces , and . anyway.
  ///
  /// Ruled on Dec 22, 2026, after he was shown the frames: Arabic-Indic digits
  /// with the ordinary comma and dot, in the display formatter and in the
  /// amount field, because the field and the keypad under it have to be one
  /// numeral system and a separator the keypad cannot produce is worse than
  /// one that is only typographically off. Not a default - a decision, and the
  /// amount sweep carries it. Do not reopen it from the older note that said
  /// the Arabic marks were the plan; that note is superseded. See
  /// docs/DECISIONS.md.
  static const String arabicDecimal = '.';
  static const String arabicGroup = ',';

  /// The size that makes an Arabic-Indic digit read at the same optical weight
  /// as a Latin digit of [size]. The Arabic glyphs sit smaller in the same
  /// point size, so a figure would otherwise shrink when the language changes.
  static double optical(double size) => _arabicIndic ? size * 1.34 : size;

  /// The numeral set follows the language the app is drawing in. Arabic gets
  /// Arabic-Indic digits; anything else keeps Latin digits. Under the display
  /// setting the language still decides what "auto" means; it does not decide
  /// the digits on its own.
  static void setLanguageCode(String? code) {
    _languageCode = (code == null || code.isEmpty) ? null : code;
    final c = (code ?? '').toLowerCase();
    _languageArabic = c == 'ar' || c.startsWith('ar-') || c.startsWith('ar_');
    _forced = null;
    _recompute();
  }

  /// The display setting: 'latin' unifies every figure to 123; anything else
  /// (including 'auto' and null) leaves the language in charge.
  static void setStyle(String? style) {
    _style = (style ?? '').trim().toLowerCase() == 'latin'
        ? NumeralStyle.latin
        : NumeralStyle.auto;
    _recompute();
  }

  /// Latin digits only, for a test or a fixture that needs the other set.
  static void setArabicIndic(bool value) {
    _forced = value;
    _arabicIndic = value;
  }

  /// The digits in an already-built string, in the app's numeral set. Every
  /// other character, including letters and separators, is left alone.
  static String digits(String s) {
    if (!_arabicIndic || s.isEmpty) return s;
    final out = StringBuffer();
    for (final rune in s.runes) {
      if (rune >= 0x30 && rune <= 0x39) {
        out.write(_eastern[rune - 0x30]);
      } else {
        out.writeCharCode(rune);
      }
    }
    return out.toString();
  }

  /// The same string with any Arabic-Indic digits turned back into Latin ones,
  /// so what a field shows can be read by the parser underneath it.
  static String toLatin(String s) {
    if (s.isEmpty) return s;
    final out = StringBuffer();
    for (final rune in s.runes) {
      if (rune >= 0x0660 && rune <= 0x0669) {
        out.writeCharCode(0x30 + rune - 0x0660);
      } else if (rune >= 0x06F0 && rune <= 0x06F9) {
        out.writeCharCode(0x30 + rune - 0x06F0);
      } else {
        out.writeCharCode(rune);
      }
    }
    return out.toString();
  }

  /// A figure as the app writes it: digits plus the decimal and thousands
  /// marks. Use for a number that is already a string, such as what someone
  /// typed into the amount field.
  static String figure(String s) {
    if (!_arabicIndic || s.isEmpty) return s;
    return digits(s).replaceAll(',', arabicGroup).replaceAll('.', arabicDecimal);
  }

  /// A number as the app writes it: grouping on thousands, [decimals] places,
  /// the language's digits and marks.
  static String number(num value, {int decimals = 0, bool grouping = true}) {
    var v = value;
    if (v.isNaN || v.isInfinite) v = 0;
    final pattern = StringBuffer(grouping ? '#,##0' : '0');
    if (decimals > 0) {
      pattern.write('.');
      pattern.write('0' * decimals);
    }
    final text = NumberFormat(pattern.toString(), 'en_US').format(v);
    if (!_arabicIndic) return text;
    return digits(
        text.replaceAll(',', arabicGroup).replaceAll('.', arabicDecimal));
  }

  /// Money: two decimals, grouped.
  static String amount(num value) => number(value, decimals: 2);

  /// A whole count: accounts, transactions, days, taps.
  static String count(num value) => number(value, decimals: 0);

  /// A measured value that is not money, such as a rate or a share.
  static String decimal(num value, {int decimals = 1}) =>
      number(value, decimals: decimals);

  /// A signed figure where the sign only appears when there is something to
  /// sign, in the app's numeral set.
  static String signed(num value, {int decimals = 2, bool grouping = true}) {
    final text = number(value.abs(), decimals: decimals, grouping: grouping);
    if (value.isNaN || value.isInfinite) return text;
    if ((value.abs() * 100).round() == 0 && decimals <= 2) return text;
    return '${value < 0 ? '-' : '+'}$text';
  }

  /// A sign and a figure as one left-to-right run, so the sign stays in front
  /// of the digits instead of drifting to the far end of an Arabic line. The
  /// isolate is invisible; it only tells the text layout that these characters
  /// belong together.
  /// A sign and its number as one run, in either digit set.
  ///
  /// The isolate used to be added only for Arabic-Indic digits, so an Arabic
  /// page showing Latin digits let bidi split the minus off the end of the
  /// figure: "EGP 835.00-". The isolate is invisible in a Latin line and
  /// decisive in an Arabic one, so it is always written.
  static String signedRun(String sign, String text) =>
      '\u2066$sign$text\u2069';

  /// The text without the bidi isolates the formatters add for the screen.
  /// Use it wherever a formatted figure becomes stored data rather than a
  /// picture - a label kept in the trash, an exported file - so an invisible
  /// control never lands in his own records.
  static String plain(String text) =>
      text.replaceAll('\u2066', '').replaceAll('\u2069', '');

  /// A percent, such as "42%" or "٤٢٪".
  static String percent(num value, {int decimals = 0, bool showPlus = false}) {
    final text = '${showPlus && value >= 0 ? '+' : ''}${number(value, decimals: decimals)}';
    // Keep the percent glyph in the number's LTR run even inside Arabic copy.
    return _arabicIndic ? '\u2066$text٪\u2069' : '$text%';
  }

  /// The currency as the sentence around it writes it. A three-letter code is
  /// a Latin token dropped into an Arabic sentence, and the reader has to
  /// switch direction mid-line for it; Arabic says ج.م instead. A code with no
  /// Arabic name of its own keeps its letters, because inventing one is worse
  /// than the code.
  static String currency(String code) {
    if (!_arabicIndic) return code;
    switch (code.toUpperCase()) {
      case 'EGP':
        return 'ج.م';
      case 'SAR':
        return 'ر.س';
      case 'SYP':
        return 'ل.س';
      case 'AED':
        return 'د.إ';
      case 'KWD':
        return 'د.ك';
      case 'QAR':
        return 'ر.ق';
      case 'USD':
        return r'$';
      case 'EUR':
        return '€';
      case 'GBP':
        return '£';
    }
    return code;
  }
}

/// A [DateFormat] that writes a date the way the app's language writes it.
///
/// It is a DateFormat, so every existing type annotation, parameter and
/// `formatter ?? ...` default still fits. What changes is the output: in
/// Arabic the month is spelled in Arabic and the day is marked ص or م, and
/// the figures are Arabic-Indic. Spelling the month matters beyond taste: a
/// date left as "18 December 2026" with Arabic digits is one mixed-direction
/// string, and the reader gets its pieces out of order. Parsing is untouched,
/// because a date read back as a key must stay Latin.
/// A date in the app's own words.
///
/// Note for anything that formats a date outside a built widget tree - a
/// background isolate, a notification, a bare test: this needs the locale's
/// date symbols, and nothing in the app calls initializeDateFormatting. They
/// arrive through the Material localizations delegate when the app builds, so
/// code off the tree must call `initializeDateFormatting(locale)` itself or
/// throw LocaleDataException for Arabic. Inside the app, this just works.
class AppDate extends DateFormat {
  /// The locale is the caller's when it names one, and the app's interface
  /// language otherwise. It is deliberately not `Intl.defaultLocale`: a screen
  /// that was told to draw Arabic must spell its months in Arabic even where
  /// nothing set that global - a frame harness, a background isolate, a test.
  /// The budgets card's due line read "٣١ Dec" for exactly that reason.
  AppDate([String? newPattern, String? locale])
      : super(_displayPattern(newPattern), locale ?? Numerals.languageCode);

  static String? _displayPattern(String? pattern) {
    if (pattern == null || !pattern.contains('MMM')) return pattern;
    // Named months are read in prose, without a padded day. Preserve numeric
    // dates and file/record keys, whose width is intentional.
    return pattern.replaceAll(RegExp(r'\bdd\b'), 'd');
  }

  static const List<String> _months = [
    'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
    'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
  ];

  /// Weekdays by [DateTime.weekday]: Monday is 1.
  static const List<String> _weekdays = [
    'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد',
  ];

  @override
  String format(DateTime date) {
    var out = super.format(date);
    // The locale this formatter was built with, which is the one it was told:
    // a header given the screen's language must spell its month in that
    // language, not in whatever the global happened to be.
    final arabic = locale.startsWith('ar');
    if (arabic) {
      // The weekday and the month are the app's words, not the user's data:
      // on an Arabic screen they are Arabic whatever the digits setting is.
      for (var d = 0; d < 7; d++) {
        final day = DateTime(2026, 6, 1 + d);
        final name = _weekdays[day.weekday - 1];
        final full = DateFormat.EEEE('en_US').format(day);
        final short = DateFormat.E('en_US').format(day);
        if (out.contains(full)) out = out.replaceAll(full, name);
        if (out.contains(short)) out = out.replaceAll(short, name);
      }
      for (var m = 0; m < 12; m++) {
        final full = DateFormat.MMMM('en_US').format(DateTime(2026, m + 1, 1));
        final short = DateFormat.MMM('en_US').format(DateTime(2026, m + 1, 1));
        if (out.contains(full)) out = out.replaceAll(full, _months[m]);
        if (out.contains(short)) out = out.replaceAll(short, _months[m]);
      }
    }
    if (!Numerals.arabicIndic) {
      // The setting is off, but intl's Arabic locale writes the digits itself.
      // A date has to follow the same numeral set as the figures beside it, so
      // the Arabic-Indic digits intl produced are turned back into Latin ones.
      return Numerals.toLatin(out);
    }
    out = out.replaceAll('AM', 'ص').replaceAll('PM', 'م');
    return Numerals.digits(out);
  }
}
