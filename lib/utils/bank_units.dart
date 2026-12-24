// lib/utils/bank_units.dart
//
// One place that puts a number in front of a unit, in both languages.
//
// English has two forms and Arabic has three, and the numeral picks the form
// in Arabic: one takes the singular with no tanween (١ شهر), three to ten take
// the plural (٣ أشهر), eleven and up take the singular with the accusative
// tanween (١٢ شهرًا). Written out per chip, that rule is forgotten by the next
// set of choices, so every chip in the reader goes through here.
import '../l10n/app_localizations.dart';
import 'numerals.dart';

/// What is being counted. Each one carries its forms in the localization.
enum BankUnit { months, hours, minutes, messages }

String bankUnitLabel(
  AppLocalizations l10n, {
  required int count,
  required BankUnit unit,
  required bool arabic,
}) {
  final n = count.abs();
  String word;
  if (arabic) {
    if (n == 1) {
      word = switch (unit) {
        BankUnit.months => l10n.bank_unitMonthOne,
        BankUnit.hours => l10n.bank_unitHourOne,
        BankUnit.minutes => l10n.bank_unitMinuteOne,
        BankUnit.messages => l10n.bank_unitMessageOne,
      };
    } else if (n == 2) {
      // Arabic has a dual, and it carries the count on its own: رسالتان, not
      // ٢ رسالة.
      return switch (unit) {
        BankUnit.months => l10n.bank_unitMonthTwo,
        BankUnit.hours => l10n.bank_unitHourTwo,
        BankUnit.minutes => l10n.bank_unitMinuteTwo,
        BankUnit.messages => l10n.bank_unitMessageTwo,
      };
    } else if (n >= 3 && n <= 10) {
      word = switch (unit) {
        BankUnit.months => l10n.bank_unitMonthFew,
        BankUnit.hours => l10n.bank_unitHourFew,
        BankUnit.minutes => l10n.bank_unitMinuteFew,
        BankUnit.messages => l10n.bank_unitMessageFew,
      };
    } else {
      word = switch (unit) {
        BankUnit.months => l10n.bank_unitMonthMany,
        BankUnit.hours => l10n.bank_unitHourMany,
        BankUnit.minutes => l10n.bank_unitMinuteMany,
        BankUnit.messages => l10n.bank_unitMessageMany,
      };
    }
  } else {
    final one = n == 1;
    word = switch (unit) {
      BankUnit.months =>
        one ? l10n.bank_unitMonthOne : l10n.bank_unitMonthFew,
      BankUnit.hours => one ? l10n.bank_unitHourOne : l10n.bank_unitHourFew,
      BankUnit.minutes =>
        one ? l10n.bank_unitMinuteOne : l10n.bank_unitMinuteFew,
      BankUnit.messages =>
        one ? l10n.bank_unitMessageOne : l10n.bank_unitMessageFew,
    };
  }
  return '${Numerals.count(count)} $word';
}
