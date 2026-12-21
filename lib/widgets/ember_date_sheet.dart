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
  late int _hour;
  late int _minute;

  @override
  void initState() {
    super.initState();
    _date = DateTime(widget.initial.year, widget.initial.month, widget.initial.day);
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
                child: CalendarDatePicker(
                  key: const Key('dateTimeCalendar'),
                  initialDate: _date,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                  onDateChanged: (d) =>
                      setState(() => _date = DateTime(d.year, d.month, d.day)),
                ),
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
                  '$hour12',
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
                  minuteText,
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
