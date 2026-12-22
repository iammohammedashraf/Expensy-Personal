// lib/widgets/ember_date_sheet.dart
// The date and the time in one sheet. The entry's date row used to open the
// calendar and then, on OK, a second dialog for the time: one task split over
// two pop-ups. Here the calendar, the hour, the minute and the AM/PM marker
// sit on one surface and the sheet closes with the moment he picked.
//
// The sheet is a floating card that drags like the rest of this batch: at rest
// the time is digital - the arrows, and any digit can be tapped and typed over.
// Dragged up, the time area grows into a dial with two hands he can move, and
// the digital value stays above it so what will be saved is never ambiguous.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_localizations.dart';
import '../theme/ember.dart';
import '../theme/glass.dart';
import 'ember_time_picker.dart';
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

  /// The app is always 12-hour: the hour segment reads 1..12 and the period
  /// sits beside it. The stored hour stays 0..23, so the dial, the save and
  /// every other screen keep one number.
  bool get _isPm => _hour >= 12;
  int get _hour12 {
    final h = _hour % 12;
    return h == 0 ? 12 : h;
  }

  String get _hour12Text => _hour12.toString().padLeft(2, '0');

  /// 0 is the date step, 1 is the time step. He described a flow, not a
  /// draggable sheet: the date first, Next, then the time.
  int _step = 0;

  /// The typed time, kept in step with the dial in both directions. One
  /// controller per segment: the active segment is the field.
  late final TextEditingController _timeCtrl;
  late final TextEditingController _hourCtrl;
  late final TextEditingController _minuteCtrl;

  String get _minuteText => _minute.toString().padLeft(2, '0');

  @override
  void initState() {
    super.initState();
    _date = DateTime(
        widget.initial.year, widget.initial.month, widget.initial.day);
    _cursor = DateTime(_date.year, _date.month, 1);
    _hour = widget.initial.hour;
    _minute = widget.initial.minute;
    _hourCtrl = TextEditingController(text: _hour12Text);
    _minuteCtrl = TextEditingController(
        text: _minute.toString().padLeft(2, '0'));
    _timeCtrl = TextEditingController(
        text: '${_hour.toString().padLeft(2, '0')}:'
            '${_minute.toString().padLeft(2, '0')}');
  }

  @override
  void dispose() {
    _hourCtrl.dispose();
    _minuteCtrl.dispose();
    _timeCtrl.dispose();
    super.dispose();
  }

  /// Writes the hour and minute back into the typed field when the dial moved.
  void _syncTyped() {
    final text = '${_hour.toString().padLeft(2, '0')}:'
        '${_minute.toString().padLeft(2, '0')}';
    final hh = _hour12Text;
    final mm = _minuteText;
    if (_hourCtrl.text != hh) {
      _hourCtrl.value = TextEditingValue(
          text: hh, selection: TextSelection.collapsed(offset: hh.length));
    }
    if (_minuteCtrl.text != mm) {
      _minuteCtrl.value = TextEditingValue(
          text: mm, selection: TextSelection.collapsed(offset: mm.length));
    }
    if (_timeCtrl.text == text) return;
    _timeCtrl.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  void _popWithValue() => Navigator.of(context).pop(
      DateTime(_date.year, _date.month, _date.day, _hour, _minute));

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
              ? const BoxDecoration(color: Ember.accent, shape: BoxShape.circle)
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
          for (var k = row.length; k < 7; k++)
            const Expanded(child: SizedBox(height: 40)),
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
                onPressed: () => setState(() =>
                    _cursor = DateTime(_cursor.year, _cursor.month - 1, 1)),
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
                onPressed: () => setState(() =>
                    _cursor = DateTime(_cursor.year, _cursor.month + 1, 1)),
                icon:
                    const Icon(Icons.chevron_right_rounded, color: Ember.muted),
              ),
            ],
          ),
        ),
        Row(
          children: [
            for (var li = 0; li < labels.length; li++)
              Expanded(
                child: Center(
                  child: Text(
                    labels[li],
                    key: Key('weekday-$li'),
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
    final screen = MediaQuery.of(context).size;
    return Material(
      type: MaterialType.transparency,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          // The keyboard must not cover what he is typing: the card sits above
          // it while it is up.
          // The keyboard lift lives in showGlassSheet, for every sheet.
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Container(
            constraints: BoxConstraints(
              maxHeight: screen.height * 0.82,
              minHeight: 96,
            ),
            decoration: BoxDecoration(
              color: Ember.surfaceSunken,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: Ember.line),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x66000000),
                  blurRadius: 30,
                  spreadRadius: -6,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Column(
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
                        padding:
                            const EdgeInsetsDirectional.only(start: 6, bottom: 4),
                        child: Text(
                          l10n.picker_dateTimeTitle,
                          style: const TextStyle(
                              color: Ember.text,
                              fontSize: 18,
                              fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                ),
                // Two steps, one at a time: the date, then the time. The change
                // slides and fades rather than snapping.
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 240),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                              begin: const Offset(0.08, 0), end: Offset.zero)
                          .animate(animation),
                      child: child,
                    ),
                  ),
                  child: _step == 0
                      ? Padding(
                          key: const ValueKey('dateStep'),
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                          child: _calendar(context),
                        )
                      : Padding(
                          key: ValueKey('timeStep$_step'),
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                          child: _timeStep(context, l10n),
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  child: Row(
                    children: [
                      if (_step > 0)
                        EmberPill(
                          key: const Key('dateTimeBack'),
                          label: '',
                          icon: Icons.chevron_left_rounded,
                          accent: Ember.accent,
                          onTap: () {
                            AppHaptics.tap(context, HapticStrength.selection);
                            setState(() => _step -= 1);
                          },
                        ),
                      const Spacer(),
                      // Two steps now: the date, then the time. The third was
                      // the dial's second half, and the dial is gone.
                      if (_step < 1)
                        EmberPill(
                          key: const Key('dateTimeNext'),
                          label: l10n.picker_next,
                          icon: Icons.chevron_right_rounded,
                          selected: true,
                          accent: Ember.accent,
                          onTap: () {
                            AppHaptics.tap(context, HapticStrength.selection);
                            setState(() => _step += 1);
                          },
                        )
                      else
                        EmberPill(
                          key: const Key('dateTimeDone'),
                          label: l10n.picker_done,
                          icon: Icons.check_rounded,
                          selected: true,
                          accent: Ember.accent,
                          onTap: _popWithValue,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The time step: one line that shows the time and opens the app's time
  /// picker. The picking itself is the framework picker - the same one the
  /// Edit screen opens - so a minute like 07 is reachable by dragging or by
  /// typing, and there is one mechanism for time in the whole app.
  Future<void> _pickTime(AppLocalizations l10n) async {
    final picked = await showEmberTimePicker(context,
        initial: TimeOfDay(hour: _hour, minute: _minute));
    if (picked == null || !mounted) return;
    setState(() {
      _hour = picked.hour;
      _minute = picked.minute;
      _syncTyped();
    });
  }

  Widget _timeStep(BuildContext context, AppLocalizations l10n) {
    final period = _isPm ? l10n.picker_periodPm : l10n.picker_periodAm;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GestureDetector(
          key: const Key('dateTimeTimeField'),
          behavior: HitTestBehavior.opaque,
          onTap: () => _pickTime(l10n),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            decoration: BoxDecoration(
              color: Ember.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Ember.tint(Ember.accent, 0.28)),
            ),
            child: Row(children: [
              const Icon(Icons.schedule_rounded,
                  size: 18, color: Ember.muted),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '$_hour12Text:$_minuteText',
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(
                      color: Ember.text,
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: Ember.tint(Ember.accent, 0.14),
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: Ember.tint(Ember.accent, 0.34)),
                ),
                child: Text(
                  period,
                  style: const TextStyle(
                      color: Ember.accent,
                      fontSize: 12,
                      fontWeight: FontWeight.w800),
                ),
              ),
            ]),
          ),
        ),
      ],
    );
  }
}
