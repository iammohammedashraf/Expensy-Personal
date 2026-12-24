// The three additions and the digits setting, at the seams a render test would
// not see: the numeral layer the setting sits above, the settings field that
// carries it, the Arabic strings that still carry digits of their own, and the
// line a long press copies.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:expensy/utils/app_version.dart';

import 'package:expensy/l10n/app_localizations_ar.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/utils/numerals.dart';
import 'package:expensy/widgets/version_sheet.dart';

final RegExp _eastern = RegExp(r'[\u0660-\u0669]');
final RegExp _latin = RegExp(r'[0-9]');

void main() {
  tearDown(() {
    Numerals.setStyle('auto');
    Numerals.setLanguageCode('en');
  });

  group('the digits setting', () {
    test('the language decides while the setting says auto', () {
      Numerals.setLanguageCode('ar');
      expect(Numerals.arabicIndic, isTrue);
      expect(_eastern.hasMatch(Numerals.amount(1234.5)), isTrue);
      Numerals.setLanguageCode('en');
      expect(Numerals.arabicIndic, isFalse);
      expect(_latin.hasMatch(Numerals.amount(1234.5)), isTrue);
    });

    test('latin writes 123 on an Arabic screen', () {
      Numerals.setLanguageCode('ar');
      Numerals.setStyle('latin');
      final figure = Numerals.amount(1234.5);
      expect(Numerals.arabicIndic, isFalse);
      expect(_eastern.hasMatch(figure), isFalse,
          reason: 'got "$figure": the setting is the whole point of D-002');
      expect(figure, '1,234.50');
    });

    test('auto hands the choice back to the language', () {
      Numerals.setLanguageCode('ar');
      Numerals.setStyle('latin');
      Numerals.setStyle('auto');
      expect(Numerals.arabicIndic, isTrue);
    });

    test('a count in a sentence follows the setting too', () {
      Numerals.setLanguageCode('ar');
      Numerals.setStyle('latin');
      expect(Numerals.count(45), '45');
      Numerals.setStyle('auto');
      expect(Numerals.count(45), '٤٥');
    });
  });

  group('the settings field', () {
    test('defaults to auto and survives a backup round trip', () {
      expect(AppSettings().numeralStyle, 'auto');
      final carried = AppSettings(numeralStyle: 'latin');
      final restored = AppSettings.fromJson(
          jsonDecode(jsonEncode(carried.toJson())) as Map<String, dynamic>);
      expect(restored.numeralStyle, 'latin');
    });

    test('a value it does not know falls back to auto', () {
      final restored = AppSettings.fromJson({'numeralStyle': 'roman'});
      expect(restored.numeralStyle, 'auto');
    });
  });

  group('the Arabic strings', () {
    test('no used string still carries an Arabic-Indic digit', () {
      final arb = jsonDecode(File('lib/l10n/app_ar.arb').readAsStringSync())
          as Map<String, dynamic>;
      final carrying = <String>[
        for (final e in arb.entries)
          if (!e.key.startsWith('@') &&
              e.value is String &&
              _eastern.hasMatch(e.value as String))
            e.key,
      ];
      // Four messages no screen calls; they are the known debt, and this list
      // is what keeps a new literal from slipping in unnoticed.
      expect(carrying, unorderedEquals([
        'insights_12MonthTrend',
        'statistics_6MonthOverviewAccount',
        'statistics_6MonthOverview',
        'settings_textSizePreview',
      ]));
    });

    test('a label that names a count follows the setting too', () {
      // The period label and the trash retention label carried their numbers
      // as ARB literals, a ٣٠ written straight into the copy, so the 123
      // setting could not reach them. They take the count from Numerals now,
      // like every other count the app prints.
      final ar = AppLocalizationsAr();
      Numerals.setLanguageCode('ar');
      expect(ar.settings_periodLast30(Numerals.count(30)), 'آخر ٣٠ يوم');
      expect(ar.settings_trashRetentionDays(Numerals.count(7)), '٧ يوم');
      Numerals.setStyle('latin');
      expect(ar.settings_periodLast30(Numerals.count(30)), 'آخر 30 يوم');
      expect(ar.settings_trashRetentionDays(Numerals.count(7)), '7 يوم');
    });
  });

  group('the version line', () {
    test('prints the release identity, the name and the build once', () {
      final line = versionCopyLine();
      // The build's own identity, not a literal: a line pinned to one version
      // fails the next build for being the next build.
      expect(line,
          'Qirsh $kAppVersion · $kAppVersionName · build $kAppBuild');
      expect('build'.allMatches(line).length, 1);
    });
  });
}
