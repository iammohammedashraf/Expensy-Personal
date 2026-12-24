// lib/theme/app_theme.dart
import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import '../widgets/rounded_square_border.dart';
import '../utils/numerals.dart';

// ── Seed colors ─────────────────────────────────────────────────────────────
const Map<String, Color> kSeedColors = {
  'violet': Color(0xFF6750A4),
  'blue': Color(0xFF0061A4),
  'green': Color(0xFF386A1F),
  'rose': Color(0xFF9C4257),
  'amber': Color(0xFF785900),
  'teal': Color(0xFF006874),
  'orange': Color(0xFFBF360C),
  'indigo': Color(0xFF283593),
  'cyan': Color(0xFF00838F),
  'pink': Color(0xFFAD1457),
  'lime': Color(0xFF558B2F),
  'deep_purple': Color(0xFF4527A0),
  'crimson': Color(0xFFB71C1C),
  'midnight': Color(0xFF1A237E),
  // Greens
  'forest': Color(0xFF1B5E20),
  'mint': Color(0xFF00695C),
  'olive': Color(0xFF827717),
  'sage': Color(0xFF33691E),
  // Blues
  'sky': Color(0xFF0277BD),
  'navy': Color(0xFF0D47A1),
  'cobalt': Color(0xFF1565C0),
  'ocean': Color(0xFF006064),
  // Others
  'coral': Color(0xFFD84315),
  'gold': Color(0xFFF9A825),
  'slate': Color(0xFF37474F),
  'magenta': Color(0xFF880E4F),
  'turquoise': Color(0xFF004D40),
  'brown': Color(0xFF4E342E),
  'lavender': Color(0xFF6A1B9A),
};

/// The same palette names in Arabic, so the accent row does not print an
/// English colour word inside an Arabic screen.
const Map<String, String> kSeedLabelsAr = {
  'violet': 'بنفسجي',
  'blue': 'أزرق',
  'green': 'أخضر',
  'rose': 'وردي',
  'amber': 'عنبري',
  'teal': 'أزرق مخضر',
  'orange': 'برتقالي',
  'indigo': 'نيلي',
  'cyan': 'سماوي',
  'pink': 'زهري',
  'lime': 'ليموني',
  'deep_purple': 'بنفسجي غامق',
  'crimson': 'قرمزي',
  'midnight': 'أزرق ليلي',
  'forest': 'أخضر غامق',
  'mint': 'نعناعي',
  'olive': 'زيتوني',
  'sage': 'مريمي',
  'sky': 'أزرق سماوي',
  'navy': 'كحلي',
  'cobalt': 'أزرق كوبالت',
  'ocean': 'أزرق محيطي',
  'coral': 'مرجاني',
  'gold': 'ذهبي',
  'slate': 'رمادي مزرق',
  'magenta': 'أرجواني',
  'turquoise': 'فيروزي',
  'brown': 'بني',
  'lavender': 'لافندر',
};

const Map<String, String> kSeedLabels = {
  'violet': 'Violet',
  'blue': 'Blue',
  'green': 'Green',
  'rose': 'Rose',
  'amber': 'Amber',
  'teal': 'Teal',
  'orange': 'Orange',
  'indigo': 'Indigo',
  'cyan': 'Cyan',
  'pink': 'Pink',
  'lime': 'Lime',
  'deep_purple': 'Deep Purple',
  'crimson': 'Crimson',
  'midnight': 'Midnight',
  'forest': 'Forest',
  'mint': 'Mint',
  'olive': 'Olive',
  'sage': 'Sage',
  'sky': 'Sky Blue',
  'navy': 'Navy',
  'cobalt': 'Cobalt',
  'ocean': 'Ocean',
  'coral': 'Coral',
  'gold': 'Gold',
  'slate': 'Slate',
  'magenta': 'Magenta',
  'turquoise': 'Turquoise',
  'brown': 'Brown',
  'lavender': 'Lavender',
};

// ── Semantic Accent Colors ──────────────────────────────────────────────────
const int kSuccessColorValue = 0xFF2E7D32;
const int kDangerColorValue = 0xFFC62828;
const int kCertificateColorValue = 0xFF00897B;
const int kWarningColorValue = 0xFFE65100;
const int kAssetsColorValue = 0xFF1565C0;
const int kGoldColorValue = 0xFFB8860B;

const Color kSuccessColor = Color(kSuccessColorValue);
const Color kDangerColor = Color(kDangerColorValue);
const Color kCertificateColor = Color(kCertificateColorValue);
const Color kWarningColor = Color(kWarningColorValue);
const Color kAssetsColor = Color(kAssetsColorValue);
const Color kGoldColor = Color(kGoldColorValue);

/// Returns a semantic pace/tier color based on a 0..1+ budget or utilization ratio.
Color paceTierColor(double ratio) {
  if (ratio > 1.0) return kDangerColor;
  if (ratio >= 0.85) return kWarningColor;
  return kSuccessColor;
}

/// Standard subtle hairline border color across cards and containers.
Color hairlineBorderColor(ColorScheme cs) =>
    cs.outlineVariant.withValues(alpha: 0.4);

/// Whether the given ColorScheme is rendered on a pitch-black AMOLED surface.
bool isAmoledSurface(ColorScheme cs) =>
    cs.brightness == Brightness.dark && cs.surface == Colors.black;

// ── Fonts ─────────────────────────────────────────────────────────────────────
/// Key stored in AppSettings.appFont → display label shown in Settings UI.
const Map<String, String> kFonts = {
  'default': 'System Default',
  'plus_jakarta_sans': 'Plus Jakarta Sans',
  'dm_sans': 'DM Sans',
  'inter': 'Inter',
  'nunito_sans': 'Nunito Sans',
  'space_grotesk': 'Space Grotesk',
  'outfit': 'Outfit',
  'sora': 'Sora',
  'poppins': 'Poppins',
  'nunito': 'Nunito',
};

/// Bundled font families (see pubspec). Fonts ship inside the app, so they
/// apply offline and on every screen, including dialogs and sheets.
String? _fontFamilyFor(String font) {
  switch (font) {
    case 'plus_jakarta_sans':
      return 'Plus Jakarta Sans';
    case 'dm_sans':
      return 'DM Sans';
    case 'inter':
      return 'Inter';
    case 'nunito_sans':
      return 'Nunito Sans';
    case 'space_grotesk':
      return 'Space Grotesk';
    case 'outfit':
      return 'Outfit';
    case 'sora':
      return 'Sora';
    case 'poppins':
      return 'Poppins';
    case 'nunito':
      return 'Nunito';
    default:
      return null; // Flutter/Roboto default
  }
}

/// Bundled Arabic family. Every Arabic string and every Arabic character typed
/// into a field resolves to Tajawal, never to the device's system fallback.
/// Latin text keeps the family chosen in Settings.
const String kArabicFontFamily = 'Tajawal';

/// Bundled marks that Tajawal leaves out: the Arabic decimal and thousands
/// separators (U+066B, U+066C). Without this a figure written in Arabic-Indic
/// numerals loses its separator to a missing glyph.
const String kArabicMarksFontFamily = 'Noto Sans Arabic';

/// The fallback list every text style carries, so a font that has no Arabic
/// glyphs (all the Latin families above) hands Arabic to Tajawal, and the
/// Arabic separators to the marks family.
const List<String> kFontFallback = [
  kArabicFontFamily,
  kArabicMarksFontFamily,
];

TextTheme _applyFont(String font, TextTheme base) {
  final family = _fontFamilyFor(font);
  return base.apply(fontFamily: family, fontFamilyFallback: kFontFallback);
}

/// themeMode: 'system' | 'light' | 'dark'
/// AMOLED is now a separate bool (amoledSurfaces) decoupled from the mode.
ThemeMode resolveThemeMode(String mode) {
  switch (mode) {
    case 'light':
      return ThemeMode.light;
    case 'dark':
      return ThemeMode.dark;
    default:
      return ThemeMode.system;
  }
}

/// [dynamicScheme] — when provided (Android 12+ with themeMode='system'),
/// uses the device's wallpaper-extracted palette instead of [seed].
/// [amoled]        — forces pure-black surfaces on any dark theme.
ThemeData buildTheme({
  required String seed,
  required bool dark,
  bool amoled = false,
  String appFont = 'default',
  ColorScheme? dynamicScheme,
}) {
  final ColorScheme base;

  if (dynamicScheme != null) {
    // Device palette: apply AMOLED surface override if requested.
    base = (dark && amoled)
        ? dynamicScheme.copyWith(
            surface: Colors.black,
            surfaceContainerLow: const Color(0xFF0A0A0A),
            surfaceContainer: const Color(0xFF111111),
            surfaceContainerHigh: const Color(0xFF1A1A1A),
            surfaceContainerHighest: const Color(0xFF222222),
          )
        : dynamicScheme;
  } else {
    final seedColor = kSeedColors[seed] ?? const Color(0xFF6750A4);
    final seeded = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: dark ? Brightness.dark : Brightness.light,
    );
    base = (dark && amoled)
        ? seeded.copyWith(
            surface: Colors.black,
            surfaceContainerLow: const Color(0xFF0A0A0A),
            surfaceContainer: const Color(0xFF111111),
            surfaceContainerHigh: const Color(0xFF1A1A1A),
            surfaceContainerHighest: const Color(0xFF222222),
          )
        : seeded;
  }

  return _base(base, appFont);
}

/// Resolves popup/sheet surface color based on theme and AMOLED state.
Color popupSurfaceColor(ColorScheme cs) {
  final isDark = cs.brightness == Brightness.dark;
  if (isAmoledSurface(cs)) {
    return Colors.black;
  }
  return isDark ? cs.surfaceContainerHigh : cs.surface;
}

/// Resolves popup/sheet border side based on theme and AMOLED state.
BorderSide popupBorderSide(ColorScheme cs) {
  final isDark = cs.brightness == Brightness.dark;
  if (isAmoledSurface(cs)) {
    return BorderSide(color: cs.outlineVariant.withValues(alpha: 0.45), width: 1);
  }
  if (isDark) {
    return BorderSide(color: cs.outlineVariant.withValues(alpha: 0.2), width: 1);
  }
  return BorderSide.none;
}

ThemeData _base(ColorScheme cs, String appFont) {
  final popupBg = popupSurfaceColor(cs);
  final popupBorder = popupBorderSide(cs);
  final baseTextTheme = ThemeData(brightness: cs.brightness).textTheme;
  final fontTextTheme = _applyFont(appFont, baseTextTheme);

  // Warm gold highlight for every date and time picker.
  const gold = Color(0xFFE0B04F);
  final onGold = Colors.black.withValues(alpha: 0.87);
  return ThemeData(
    fontFamily: _fontFamilyFor(appFont),
    fontFamilyFallback: kFontFallback,
    colorScheme: cs,
    datePickerTheme: DatePickerThemeData(
      backgroundColor: popupBg,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: popupBorder,
      ),
      todayForegroundColor: WidgetStateProperty.all(gold),
      todayBorder: const BorderSide(color: gold),
      dayBackgroundColor: WidgetStateProperty.resolveWith(
          (st) => st.contains(WidgetState.selected) ? gold : null),
      dayForegroundColor: WidgetStateProperty.resolveWith((st) =>
          st.contains(WidgetState.selected) ? onGold : null),
      yearBackgroundColor: WidgetStateProperty.resolveWith(
          (st) => st.contains(WidgetState.selected) ? gold : null),
      yearForegroundColor: WidgetStateProperty.resolveWith((st) =>
          st.contains(WidgetState.selected) ? onGold : null),
      rangeSelectionBackgroundColor: gold.withValues(alpha: 0.2),
    ),
    timePickerTheme: TimePickerThemeData(
      backgroundColor: popupBg,
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: popupBorder,
      ),
      hourMinuteColor: WidgetStateColor.resolveWith((st) =>
          st.contains(WidgetState.selected)
              ? gold.withValues(alpha: 0.25)
              : cs.surfaceContainerHighest),
      dayPeriodColor: WidgetStateColor.resolveWith((st) =>
          st.contains(WidgetState.selected)
              ? gold.withValues(alpha: 0.25)
              : Colors.transparent),
      dialHandColor: gold,
      entryModeIconColor: gold,
    ),
    scaffoldBackgroundColor: cs.surface,
    useMaterial3: true,
    textTheme: fontTextTheme,
    // Android 15+ predictive back gesture support with smooth transitions.
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      // Shared-axis slide + fade (package: animations, BSD-3).
      TargetPlatform.android: SharedAxisPageTransitionsBuilder(
          transitionType: SharedAxisTransitionType.horizontal),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    }),
    appBarTheme: AppBarTheme(
      centerTitle: false,
      elevation: 0,
      backgroundColor: Colors.transparent,
      foregroundColor: cs.onSurface,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness:
            cs.brightness == Brightness.dark ? Brightness.light : Brightness.dark,
        statusBarBrightness:
            cs.brightness == Brightness.dark ? Brightness.dark : Brightness.light,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      indicatorShape: const RoundedSquareBorder(
        borderRadius: 14,
        size: 40,
      ),
      overlayColor: WidgetStateProperty.all(Colors.transparent),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final style = fontTextTheme.labelMedium ?? const TextStyle();
        if (states.contains(WidgetState.selected)) {
          return style.copyWith(
              fontSize: (style.fontSize ?? 12) - 1,
              fontWeight: FontWeight.bold);
        }
        return style.copyWith(fontSize: (style.fontSize ?? 12) - 1);
      }),
    ),
    cardTheme: CardThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 0,
      color: cs.surfaceContainerHighest.withValues(alpha: 0.3),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    listTileTheme: ListTileThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    dropdownMenuTheme: DropdownMenuThemeData(
      menuStyle: MenuStyle(
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: popupBorder,
          ),
        ),
        elevation: WidgetStateProperty.all(6),
        backgroundColor: WidgetStateProperty.all(popupBg),
        surfaceTintColor: WidgetStateProperty.all(Colors.transparent),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: popupBorder,
      ),
      elevation: 6,
      color: popupBg,
      surfaceTintColor: Colors.transparent,
    ),
    dialogTheme: DialogThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: popupBorder,
      ),
      backgroundColor: popupBg,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
      titleTextStyle: fontTextTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.3,
        color: cs.onSurface,
      ),
      contentTextStyle: fontTextTheme.bodyMedium?.copyWith(
        color: cs.onSurface.withValues(alpha: 0.75),
        height: 1.4,
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: popupBg,
      modalBackgroundColor: popupBg,
      surfaceTintColor: Colors.transparent,
      elevation: 10,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        side: popupBorder,
      ),
    ),
    menuTheme: MenuThemeData(
      style: MenuStyle(
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: popupBorder,
          ),
        ),
        elevation: WidgetStateProperty.all(6),
        backgroundColor: WidgetStateProperty.all(popupBg),
        surfaceTintColor: WidgetStateProperty.all(Colors.transparent),
      ),
    ),
    // Wherever he lands in a field: the caret is the accent, the selection
    // follows it, and the field shows its focus. One place, so it is the same
    // in every screen rather than per-field.
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: cs.primary,
      selectionColor: cs.primary.withValues(alpha: 0.30),
      selectionHandleColor: cs.primary,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder:
          OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: cs.primary, width: 2)),
    ),
  );
}

/// Drop-in replacement for [MaterialPageRoute] that inherits default
/// system-aware transition durations (300ms) which respect the device's
/// Animator Duration Scale setting.
class ExpensyRoute<T> extends MaterialPageRoute<T> {
  ExpensyRoute({required super.builder, super.settings});
}

/// Slide-up + fade route specifically for add/edit forms.
/// Keeps the familiar bottom-to-top animation for full-screen forms.
/// Uses default system-aware durations (300ms) that respect the device's
/// Animator Duration Scale setting.
class ExpensySlideUpRoute<T> extends PageRouteBuilder<T> {
  ExpensySlideUpRoute({required WidgetBuilder builder, super.settings})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) =>
              builder(context),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            );
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.06),
                  end: Offset.zero,
                ).animate(curved),
                child: child,
              ),
            );
          },
        );
}

// ── Currency ─────────────────────────────────────────────────────────────────
class CurrencyInfo {
  final String code, symbol, name;

  /// The currency's own Arabic name, when it has one. A Latin name inside an
  /// Arabic picker reads as a foreign word, so the list writes this instead.
  final String? nameAr;
  const CurrencyInfo(this.code, this.symbol, this.name, {this.nameAr});

  /// The name to show in [arabic]: Arabic when it is known, else the English.
  String displayName({required bool arabic}) =>
      arabic ? (nameAr ?? name) : name;
}

const List<CurrencyInfo> kCurrencies = [
  CurrencyInfo('USD', r'$', 'US Dollar'),
  CurrencyInfo('EUR', '€', 'Euro'),
  CurrencyInfo('GBP', '£', 'British Pound'),
  CurrencyInfo('BRL', r'R$', 'Brazilian Real'),
  CurrencyInfo('CAD', r'C$', 'Canadian Dollar'),
  CurrencyInfo('AUD', r'A$', 'Australian Dollar'),
  CurrencyInfo('EGP', 'EGP', 'Egyptian Pound'),
  CurrencyInfo('SAR', 'SR', 'Saudi Riyal'),
  CurrencyInfo('AED', 'د.إ', 'UAE Dirham'),
  CurrencyInfo('KWD', 'KD', 'Kuwaiti Dinar'),
  CurrencyInfo('QAR', 'QR', 'Qatari Riyal'),
  CurrencyInfo('BHD', 'BD', 'Bahraini Dinar'),
  CurrencyInfo('OMR', 'OMR', 'Omani Rial'),
  CurrencyInfo('JOD', 'JD', 'Jordanian Dinar'),
  CurrencyInfo('MAD', 'MAD', 'Moroccan Dirham'),
  CurrencyInfo('TND', 'DT', 'Tunisian Dinar'),
  CurrencyInfo('LYD', 'LD', 'Libyan Dinar'),
  CurrencyInfo('DZD', 'DA', 'Algerian Dinar'),
  CurrencyInfo('SDG', 'SDG', 'Sudanese Pound'),
  CurrencyInfo('SYP', 'ل.س', 'Syrian Pound', nameAr: 'الليرة السورية'),
  CurrencyInfo('NGN', '₦', 'Nigerian Naira'),
  CurrencyInfo('GHS', 'GH₵', 'Ghanaian Cedi'),
  CurrencyInfo('KES', 'KSh', 'Kenyan Shilling'),
  CurrencyInfo('ZAR', 'R', 'South African Rand'),
  CurrencyInfo('ETB', 'Br', 'Ethiopian Birr'),
  CurrencyInfo('TZS', 'TSh', 'Tanzanian Shilling'),
  CurrencyInfo('UGX', 'USh', 'Ugandan Shilling'),
  CurrencyInfo('RWF', 'RF', 'Rwandan Franc'),
  CurrencyInfo('XOF', 'CFA', 'West African CFA'),
  CurrencyInfo('XAF', 'FCFA', 'Central African CFA'),
  CurrencyInfo('MZN', 'MT', 'Mozambican Metical'),
  CurrencyInfo('ZMW', 'ZK', 'Zambian Kwacha'),
  CurrencyInfo('JPY', '¥', 'Japanese Yen'),
  CurrencyInfo('CNY', '¥', 'Chinese Yuan'),
  CurrencyInfo('INR', '₹', 'Indian Rupee'),
  CurrencyInfo('KRW', '₩', 'South Korean Won'),
  CurrencyInfo('IDR', 'Rp', 'Indonesian Rupiah'),
  CurrencyInfo('MYR', 'RM', 'Malaysian Ringgit'),
  CurrencyInfo('SGD', r'S$', 'Singapore Dollar'),
  CurrencyInfo('THB', '฿', 'Thai Baht'),
  CurrencyInfo('VND', '₫', 'Vietnamese Dong'),
  CurrencyInfo('PHP', '₱', 'Philippine Peso'),
  CurrencyInfo('PKR', 'Rs', 'Pakistani Rupee'),
  CurrencyInfo('BDT', '৳', 'Bangladeshi Taka'),
  CurrencyInfo('LKR', 'Rs', 'Sri Lankan Rupee'),
  CurrencyInfo('NPR', 'Rs', 'Nepali Rupee'),
  CurrencyInfo('MMK', 'K', 'Myanmar Kyat'),
  CurrencyInfo('TWD', r'NT$', 'Taiwan Dollar'),
  CurrencyInfo('HKD', r'HK$', 'Hong Kong Dollar'),
  CurrencyInfo('ILS', '₪', 'Israeli Shekel'),
  CurrencyInfo('TRY', '₺', 'Turkish Lira'),
  CurrencyInfo('CHF', 'Fr', 'Swiss Franc'),
  CurrencyInfo('SEK', 'kr', 'Swedish Krona'),
  CurrencyInfo('NOK', 'kr', 'Norwegian Krone'),
  CurrencyInfo('DKK', 'kr', 'Danish Krone'),
  CurrencyInfo('PLN', 'zł', 'Polish Zloty'),
  CurrencyInfo('CZK', 'Kč', 'Czech Koruna'),
  CurrencyInfo('HUF', 'Ft', 'Hungarian Forint'),
  CurrencyInfo('RON', 'lei', 'Romanian Leu'),
  CurrencyInfo('BGN', 'лв', 'Bulgarian Lev'),
  CurrencyInfo('RUB', '₽', 'Russian Ruble'),
  CurrencyInfo('UAH', '₴', 'Ukrainian Hryvnia'),
  CurrencyInfo('GEL', '₾', 'Georgian Lari'),
];

CurrencyInfo currencyInfo(String code) => kCurrencies
    .firstWhere((c) => c.code == code, orElse: () => kCurrencies.first);

/// "1,234.56 EGP" / "-1,234.56 EGP": number first, the currency after a
/// space, always two decimals, minus before the number. The digits, the marks
/// and the currency's own name come from [Numerals], so the same call writes
/// ١,٢٣٤.٥٦ ج.م in Arabic. A minus and the figure it belongs to are one
/// left-to-right run, so the sign stays in front of the digits instead of
/// drifting to the far end of an Arabic line.
String formatAmount(double amount, String code) =>
    moneyAmount(amount, code);

/// A signed amount where the sign only appears when there is something to
/// sign: a zero expense reads "0.00 EGP", never "-0.00 EGP".
String signedAmount(double amount, String code, String sign) =>
    moneyAmount(amount, code, sign: sign);

/// The one way the app writes an amount.
///
/// One figure, one run: sign, whole number, fraction and currency, wrapped in a
/// left-to-right isolate so the reading direction of the page cannot reorder
/// them. The sign is U+2212, the minus an Arabic reader expects, in both
/// languages - a figure written with an ASCII hyphen beside one written with a
/// real minus was two amounts disagreeing about how they are spelled.
///
/// Everything that prints money goes through this: a row, a total, a card, the
/// activity log. A second builder is how the same amount came to read three
/// different ways on one screen.
/// The figure on its own, with its sign and nothing after it: the run a
/// surface draws when it prints the currency as a label of its own.
///
/// It is the same run [moneyAmount] builds, so a figure that is separated from
/// its unit still reads with the sign attached and the digits in one
/// left-to-right order. A surface must never strip the unit off a finished
/// amount string: that is how the Accounts overview came to print "EGP EGP"
/// when the amount grew an isolate and the strip stopped matching.
String moneyFigure(num amount, {String sign = ''}) {
  var v = amount.toDouble();
  if (v.isNaN || v.isInfinite) v = 0;
  final rounded = (v.abs() * 100).round() / 100;
  final negative = v < 0 && rounded > 0;
  final body = Numerals.amount(rounded);
  // One minus for the whole app: a caller that asks for a sign gets the same
  // U+2212 the negative branch writes, never an ASCII hyphen.
  final lead = negative || sign == '-'
      ? '\u2212'
      : (sign.isEmpty ? '' : sign);
  return '\u2066$lead$body\u2069';
}

String moneyAmount(num amount, String code, {String sign = ''}) {
  final unit = Numerals.currency(code);
  // Two isolates, and the order of the two pieces follows the language.
  //
  // The figure is isolated on its own so the sign and the digits stay one
  // object. With a single isolate the Arabic-Indic digits sit at a deeper
  // level than the Arabic unit, and the bidi algorithm put the unit between
  // the sign and the figure - the row read "- ج.م ١٬٨٤٠" and looked like a
  // figure with no currency at all.
  //
  // Then the piece that comes first: his entry-card rule is number first, then
  // the currency word, read right to left. In Arabic that puts the unit on the
  // left of the figure; in English the unit follows the figure as it always
  // has. Measured with the renderer's own boxes in a bare line, after Arabic
  // text and before it: the unit sits where the language puts it every time.
  final figureRun = moneyFigure(amount, sign: sign);
  final unitRun = '\u2066$unit\u2069';
  // The space between the two is a no-break space: the unit is part of the
  // figure, and a line that runs out of width must wrap before the amount or
  // after it, never between the number and its currency. The budgets card was
  // printing "Spent this month: 1,840.00" with "EGP" alone on the next line.
  return Numerals.arabicIndic
      ? '\u2066$unitRun\u00A0$figureRun\u2069'
      : '\u2066$figureRun\u00A0$unitRun\u2069';
}

/// Parses what the user typed in an amount field: thousands commas and
/// spaces are ignored ("12,768,999.81" -> 12768999.81).
double? parseAmountText(String? s) {
  if (s == null) return null;
  // A field in Arabic shows Arabic-Indic digits; the value it holds is still
  // the same number.
  final latin = Numerals.toLatin(s);
  return double.tryParse(latin.replaceAll(',', '').replaceAll(' ', '').trim());
}

final RegExp _numRun = RegExp(
    r'[\d\u0660-\u0669][\d\u0660-\u0669,]*(?:[.\u066B][\d\u0660-\u0669]*)?');

/// Adds comma thousands separators to every number in [s], leaving
/// operators, spaces and the decimal part alone ("1234.5 + 2000" ->
/// "1,234.5 + 2,000").
String groupThousandsText(String s) => s.replaceAllMapped(_numRun, (m) {
      final raw = m.group(0)!;
      final dot = raw.indexOf('.');
      final intPart = (dot < 0 ? raw : raw.substring(0, dot)).replaceAll(',', '');
      final frac = dot < 0 ? '' : raw.substring(dot);
      final b = StringBuffer();
      for (var i = 0; i < intPart.length; i++) {
        if (i > 0 && (intPart.length - i) % 3 == 0) b.write(',');
        b.write(intPart[i]);
      }
      return '$b$frac';
    });

/// The amount field beside a keypad: what the person types is shown in the
/// app's numeral set, grouped the same way in every language, so the keys and
/// the field are one control rather than two numeral systems.
class NumeralAmountFormatter extends TextInputFormatter {
  const NumeralAmountFormatter();

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final latin = Numerals.toLatin(newValue.text);
    final grouped = groupThousandsText(latin);
    final shown = Numerals.figure(grouped);
    if (shown == newValue.text) return newValue;
    // Keep the caret after the same number of significant characters: digits
    // and the decimal mark, never the grouping commas.
    final caret = newValue.selection.baseOffset.clamp(0, newValue.text.length);
    final sig = RegExp(r'[^,]');
    final before = sig.allMatches(newValue.text.substring(0, caret)).length;
    var seen = 0;
    var pos = shown.length;
    for (var i = 0; i < shown.length; i++) {
      if (seen == before) {
        pos = i;
        break;
      }
      if (shown[i] != ',') seen++;
    }
    return TextEditingValue(
      text: shown,
      selection: TextSelection.collapsed(offset: pos),
    );
  }
}

/// Live thousands grouping while typing in an amount field.
class ThousandsFormatter extends TextInputFormatter {
  const ThousandsFormatter();
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final text = newValue.text;
    final grouped = groupThousandsText(text);
    if (grouped == text) return newValue;
    // Keep the caret after the same number of digits/dots it followed.
    final caret = newValue.selection.baseOffset.clamp(0, text.length);
    final sig = RegExp(r'[^,]');
    final before = sig.allMatches(text.substring(0, caret)).length;
    var seen = 0;
    var pos = grouped.length;
    for (var i = 0; i < grouped.length; i++) {
      if (seen == before) {
        pos = i;
        break;
      }
      if (grouped[i] != ',') seen++;
    }
    if (seen < before) pos = grouped.length;
    return TextEditingValue(
        text: grouped, selection: TextSelection.collapsed(offset: pos));
  }
}

// ── Chart Category Color Resolution (#24) ────────────────────────────────────
const List<Color> kChartFallbackPalette = [
  Color(0xFF1565C0), // Cobalt
  Color(0xFFE65100), // Deep Orange
  Color(0xFF2E7D32), // Emerald
  Color(0xFF880E4F), // Magenta
  Color(0xFF00838F), // Cyan
  Color(0xFF6A1B9A), // Purple
  Color(0xFFF9A825), // Gold
  Color(0xFFAD1457), // Pink
  Color(0xFF00695C), // Mint
  Color(0xFFD84315), // Coral
  Color(0xFF283593), // Indigo
  Color(0xFF558B2F), // Lime
];

/// Resolves visually distinct, surface-contrast-safe colors for category charts,
/// prioritizing each category's configured [colorValue] so chart slices match
/// their category badges and legend dots.
List<Color> resolveCategoryChartColors(
  List<int?> colorValues,
  ColorScheme cs,
) {
  final isDark = cs.brightness == Brightness.dark;
  final resolved = <Color>[];
  final usedHsls = <HSLColor>[];

  Color adaptForSurface(Color base) {
    final hsl = HSLColor.fromColor(base);
    final minL = isDark ? 0.48 : 0.30;
    final maxL = isDark ? 0.72 : 0.54;
    final clampedL = hsl.lightness.clamp(minL, maxL);
    final minSat = hsl.saturation < 0.25 ? 0.35 : hsl.saturation;
    return hsl.withLightness(clampedL).withSaturation(minSat.clamp(0.0, 1.0)).toColor();
  }

  bool isTooClose(HSLColor a, HSLColor b) {
    final hueDiff = (a.hue - b.hue).abs();
    final wrappedHueDiff = hueDiff > 180 ? 360 - hueDiff : hueDiff;
    return wrappedHueDiff < 22 && (a.lightness - b.lightness).abs() < 0.16;
  }

  int fallbackIdx = 0;
  for (final val in colorValues) {
    Color candidate = val != null
        ? adaptForSurface(Color(val))
        : adaptForSurface(kChartFallbackPalette[fallbackIdx++ % kChartFallbackPalette.length]);
    var candHsl = HSLColor.fromColor(candidate);

    if (usedHsls.any((u) => isTooClose(u, candHsl))) {
      for (int attempt = 0; attempt < kChartFallbackPalette.length; attempt++) {
        final alt = adaptForSurface(
          kChartFallbackPalette[(fallbackIdx + attempt) % kChartFallbackPalette.length],
        );
        final altHsl = HSLColor.fromColor(alt);
        if (!usedHsls.any((u) => isTooClose(u, altHsl))) {
          candidate = alt;
          candHsl = altHsl;
          fallbackIdx = (fallbackIdx + attempt + 1) % kChartFallbackPalette.length;
          break;
        }
      }
    }
    usedHsls.add(candHsl);
    resolved.add(candidate);
  }
  return resolved;
}
