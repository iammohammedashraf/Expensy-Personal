import 'package:flutter/material.dart';

import '../theme/ember.dart';
import 'numerals.dart';

/// Debts and loans used to keep only a date. Records now carry a time too.
/// Older records were saved at exactly 00:00 when only the date was picked, so
/// a time of exactly midnight is treated as "no time recorded" and is not shown.
bool hasRecordedTime(DateTime d) =>
    d.hour != 0 || d.minute != 0 || d.second != 0 || d.millisecond != 0;

/// "9:41 PM" for a record with a time, null for one without.
///
/// [locale] is the interface language: without it the day-period marker comes
/// out in English ("AM") on an Arabic screen, which is the one part of a time
/// the digits rule does not cover.
String? recordedTimeLabel(DateTime d, {String? locale}) => hasRecordedTime(d)
    ? Numerals.digits(AppDate('h:mm a', locale).format(d))
    : null;

/// "1 Dec 2026 · 9:41 PM", or just the date when there is no time.
String dateWithOptionalTime(DateTime d, {String datePattern = 'd MMM yyyy'}) {
  final date = Numerals.digits(AppDate(datePattern).format(d));
  final t = recordedTimeLabel(d);
  return t == null ? date : '$date · $t';
}

/// A newly picked date keeps the time that was already on the record.
DateTime keepTimeOfDay(DateTime pickedDate, DateTime previous) => DateTime(
    pickedDate.year,
    pickedDate.month,
    pickedDate.day,
    previous.hour,
    previous.minute,
    previous.second);

/// A newly picked time replaces the time and keeps the date.
DateTime withPickedTime(DateTime previous, TimeOfDay t) =>
    DateTime(previous.year, previous.month, previous.day, t.hour, t.minute);

/// Right-column date line of a ledger row: "5 Nov · 8:00 PM", or just
/// "5 Nov" when no time was recorded. Same format as the other rows.
String ledgerDateLabel(DateTime d) {
  // One date shape everywhere: day and month in figures for Arabic, the short
  // month for English, and the time when one was recorded.
  final lang = Numerals.arabicIndic ? 'ar' : 'en';
  return hasRecordedTime(d)
      ? emberDateTimeShort(d, lang)
      : emberDateOnlyShort(d, lang);
}
