// lib/widgets/ember_date_sheet.dart
// The date and the time in one sheet. The entry's date row used to open the
// calendar and then, on OK, a second dialog for the time: one task split over
// two pop-ups. Here the calendar, the hour, the minute and the AM/PM marker
// sit on one surface and the sheet closes with the moment he picked.
import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/ember.dart';
import '../theme/glass.dart';
import '../utils/haptics.dart';
import '../utils/numerals.dart';

Future<DateTime?> showEmberDateTimeSheet(
  BuildContext context, {
  required DateTime initial,
}) {
  return showGlassSheet<DateTime>(
    context,
    builder: (_) => _EmberDateTimeSheet(initial: initial),
  );
}

class _EmberDateTimeSheet extends StatefulWidget {
  final DateTime initial;
  const _EmberDateTimeSheet({required this.initial});

  @override
  State<_EmberDateTimeSheet> createState() => _EmberDateTimeSheetState();
}

class _EmberDateTimeSheetState extends State<_EmberDateTimeSheet> {
  late DateTime _date;
  late DateTime _cursor;
  late int _hour;
  late int _minute;

  @override
  void initState() {
    super.initState();
    _date = DateTime(widget.initial.year, widget.initial.month, widget.initial.day);
    _cursor = DateTime(_date.year, _date.month, 1);
    _hour = widget.initial.hour;
    _minute = widget.initial.minute;
  }

  void _step({int hours = 0, int minutes = 0}) {
    AppHaptics.tap(context, HapticStrength.selection);
    setState(() {
      final total = (_hour * 60 + _minute + hours * 60 + minutes) % (24 * 60);
      _hour = (total < 0 ? total + 24 * 60 : total) ~/ 60;
      _minute = (total < 0 ? total + 24 * 60 : total) % 60;
    });
  }

  void _flipMeridiem() {
    AppHaptics.tap(context, HapticStrength.selection);
    setState(() => _hour = (_hour + 12) % 24);
  }

  Widget _stepper(String keyName, String value, VoidCallback up, VoidCallback down) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          key: Key('${keyName}Up'),
          behavior: HitTestBehavior.opaque,
          onTap: up,
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            child: Icon(Icons.keyboard_arrow_up_rounded,
                size: 20, color: Ember.muted),
          ),
        ),
        Container(
          constraints: const BoxConstraints(minWidth: 46),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: Ember.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Ember.line),
          ),
          child: Text(
            value,
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: Ember.text, fontSize: 16, fontWeight: FontWeight.w800),
          ),
        ),
        GestureDetector(
          key: Key('${keyName}Down'),
          behavior: HitTestBehavior.opaque,
          onTap: down,
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            child: Icon(Icons.keyboard_arrow_down_rounded,
                size: 20, color: Ember.muted),
          ),
        ),
      ],
    );
  }

  static const List<String> _monthsEn = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];
  static const List<String> _monthsAr = [
    'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
    'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
  ];

  /// The grid is drawn here rather than borrowed, so the day numbers go
  /// through the app's numerals layer (Arabic-Indic in Arabic) and the columns
  /// follow the language's own week: Saturday first in Arabic, Sunday first in
  /// English, mirrored by the ambient direction.
  Widget _calendar(BuildContext context) {
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    final firstDay = arabic ? DateTime.saturday : DateTime.sunday;
    final monthName = (arabic ? _monthsAr : _monthsEn)[_cursor.month - 1];
    final daysInMonth = DateTime(_cursor.year, _cursor.month + 1, 0).day;
    // How many empty cells come before the 1st.
    final lead = (_cursor.weekday - firstDay + 7) % 7;
    final cells = <Widget>[];
    for (var i = 0; i < lead; i++) {
      cells.add(const SizedBox(height: 40));
    }
    for (var day = 1; day <= daysInMonth; day++) {
      final selected = _date.year == _cursor.year &&
          _date.month == _cursor.month &&
          _date.day == day;
      cells.add(GestureDetector(
        key: Key('day-$day'),
        behavior: HitTestBehavior.opaque,
        onTap: () {
          AppHaptics.tap(context, HapticStrength.selection);
          setState(() => _date = DateTime(_cursor.year, _cursor.month, day));
        },
        child: Container(
          height: 40,
          alignment: Alignment.center,
          decoration: selected
              ? const BoxDecoration(
                  color: Ember.accent, shape: BoxShape.circle)
              : null,
          child: Text(
            Numerals.digits('$day'),
            style: TextStyle(
              color: selected ? Ember.bg : Ember.text,
              fontSize: 15,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ),
      ));
    }
    final weeks = <Widget>[];
    for (var i = 0; i < cells.length; i += 7) {
      final row = cells.sublist(i, (i + 7) > cells.length ? cells.length : i + 7);
      weeks.add(Row(
        children: [
          for (final cell in row) Expanded(child: cell),
          for (var k = row.length; k < 7; k++) const Expanded(child: SizedBox(height: 40)),
        ],
      ));
    }
    final labels = arabic
        ? const ['س', 'ح', 'ن', 'ث', 'ر', 'خ', 'ج']
        : const ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
    return Column(
      key: const Key('dateTimeCalendar'),
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              IconButton(
                key: const Key('dateTimePrevMonth'),
                onPressed: () => setState(() => _cursor =
                    DateTime(_cursor.year, _cursor.month - 1, 1)),
                icon: const Icon(Icons.chevron_left_rounded, color: Ember.muted),
              ),
              Expanded(
                child: Text(
                  Numerals.digits('$monthName ${_cursor.year}'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Ember.text,
                      fontSize: 15,
                      fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(
                key: const Key('dateTimeNextMonth'),
                onPressed: () => setState(() => _cursor =
                    DateTime(_cursor.year, _cursor.month + 1, 1)),
                icon:
                    const Icon(Icons.chevron_right_rounded, color: Ember.muted),
              ),
            ],
          ),
        ),
        Row(
          children: [
            for (final label in labels)
              Expanded(
                child: Center(
                  child: Text(
                    label,
                    style: const TextStyle(
                        color: Ember.muted,
                        fontSize: 11,
                        fontWeight: FontWeight.w700),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 2),
        ...weeks,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final maxHeight = MediaQuery.of(context).size.height * 0.8;
    final hour12 = _hour % 12 == 0 ? 12 : _hour % 12;
    final minuteText = _minute.toString().padLeft(2, '0');
    return EmberPage(
      ground: false,
      glow: false,
      child: Container(
        constraints: BoxConstraints(maxHeight: maxHeight),
        decoration: glassDecoration(base: Ember.surfaceSunken),
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Ember.lineStrong,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 6, bottom: 4),
              child: Text(
                l10n.picker_dateTimeTitle,
                style: const TextStyle(
                    color: Ember.text,
                    fontSize: 18,
                    fontWeight: FontWeight.w800),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                child: _calendar(context),
              ),
            ),
            // The time sits under the calendar, pinned, so it is never below
            // the fold of the sheet he is working in.
            const SizedBox(height: 6),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 6),
                child: Text(
                  l10n.picker_timeOfDay,
                  style: const TextStyle(
                      color: Ember.muted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                _stepper(
                  'dateTimeHour',
                  Numerals.digits('$hour12'),
                  () => _step(hours: 1),
                  () => _step(hours: -1),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 2),
                  child: Text(':',
                      style: TextStyle(
                          color: Ember.text,
                          fontSize: 18,
                          fontWeight: FontWeight.w800)),
                ),
                _stepper(
                  'dateTimeMinute',
                  Numerals.digits(minuteText),
                  () => _step(minutes: 5),
                  () => _step(minutes: -5),
                ),
                const SizedBox(width: 12),
                EmberPill(
                  key: const Key('dateTimeMeridiem'),
                  label: _hour < 12 ? l10n.picker_am : l10n.picker_pm,
                  selected: true,
                  accent: Ember.accent,
                  onTap: _flipMeridiem,
                ),
                const Spacer(),
                EmberPill(
                  key: const Key('dateTimeDone'),
                  label: l10n.picker_done,
                  icon: Icons.check_rounded,
                  selected: true,
                  accent: Ember.accent,
                  onTap: () => Navigator.of(context).pop(
                    DateTime(_date.year, _date.month, _date.day, _hour, _minute),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
