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
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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


/// Arabic-Indic digits typed into a field come back as plain numbers, so the
/// value lands in the same place the arrows move.
String _latinDigits(String s) {
  const eastern = '٠١٢٣٤٥٦٧٨٩';
  final out = StringBuffer();
  for (final ch in s.split('')) {
    final i = eastern.indexOf(ch);
    out.write(i >= 0 ? '$i' : ch);
  }
  return out.toString();
}


/// A left-to-right isolate around a numeric string, so an Arabic frame reads
/// 06:20 as 06:20 instead of letting the colon swap its sides.
String _isolate(String value) => '\u2066$value\u2069';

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

  /// False at rest (digital), true once the header is dragged up (the dial).
  bool _tall = false;

  /// The height the card takes while a drag is in progress, so it follows the
  /// finger instead of jumping when it lifts. Null when nobody is dragging.
  double? _dragHeight;

  /// How far the finger has travelled, positive downward. A drag that goes up
  /// never closes the sheet; only one that goes down can.
  double _dy = 0;
  final GlobalKey _cardKey = GlobalKey();

  /// The card's height at rest, measured once from its own layout. The drag
  /// grows away from this number and shrinks back to it, in both states - the
  /// old code re-measured the card as its own baseline, so once it was tall
  /// there was nothing left to drag down to and the sheet felt stuck.
  double? _restH;

  /// The card's height with the dial up, measured the same way as the rest
  /// height. Until it is known the drag aims at the card's tallest allowed
  /// size.
  double? _tallH;

  /// True when the typed hour and minute fields are showing instead of the
  /// dial. The two are ways to set the same time, so only one is on screen.
  bool _digitalOpen = false;

  /// True while the compact date row has been tapped open into the calendar.
  /// Tapping the date has to work in the expanded state too, so the calendar
  /// is reachable without collapsing the dial.
  bool _dateOpen = false;

  @override
  void initState() {
    super.initState();
    _date = DateTime(widget.initial.year, widget.initial.month, widget.initial.day);
    _cursor = DateTime(_date.year, _date.month, 1);
    _hour = widget.initial.hour;
    _minute = widget.initial.minute;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _measureRest();
      _measureTall();
    });
  }

  void _step({int hours = 0, int minutes = 0}) {
    AppHaptics.tap(context, HapticStrength.selection);
    setState(() {
      final total = (_hour * 60 + _minute + hours * 60 + minutes) % (24 * 60);
      _hour = (total < 0 ? total + 24 * 60 : total) ~/ 60;
      _minute = (total < 0 ? total + 24 * 60 : total) % 60;
    });
  }

  void _popWithValue() => Navigator.of(context).pop(
      DateTime(_date.year, _date.month, _date.day, _hour, _minute));

  void _flipMeridiem() {
    AppHaptics.tap(context, HapticStrength.selection);
    setState(() => _hour = (_hour + 12) % 24);
  }

  /// The dial writes back into the same two numbers the digital steppers use,
  /// so the two halves of this sheet can never disagree.
  void _setFromDial({int? hour, int? minute}) {
    setState(() {
      if (hour != null) _hour = hour % 24;
      if (minute != null) _minute = minute % 60;
    });
  }

  Widget _stepper(String keyName, int value, int max, VoidCallback up,
      VoidCallback down, void Function(int) onTyped) {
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
          constraints: const BoxConstraints(minWidth: 52),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Ember.bg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Ember.line),
          ),
          // A digit can be tapped and typed over: the field takes two digits,
          // and the value lands in the same place the arrows move.
          child: SizedBox(
            width: 46,
            child: TextFormField(
            key: Key('${keyName}Field'),
            initialValue: Numerals.digits(value.toString().padLeft(2, '0')),
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(2),
            ],
            style: const TextStyle(
                color: Ember.text,
                fontSize: 17,
                fontWeight: FontWeight.w800),
            decoration: const InputDecoration(
              isDense: true,
              filled: false,
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
            onFieldSubmitted: (raw) {
              final n = int.tryParse(_latinDigits(raw));
              if (n == null) return;
              onTyped(n.clamp(0, max));
            },
          ),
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
  // Full weekday names, in DateTime.weekday order (Monday first), for the one
  // compact line the date shrinks to when the sheet is dragged up.
  static const List<String> _weekdaysEn = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday',
  ];
  static const List<String> _weekdaysAr = [
    'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد',
  ];

  static const List<String> _monthsAr = [
    'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
    'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
  ];

  /// The date does not leave the sheet when the calendar folds away for the
  /// dial: it shrinks to this one line, the weekday and the day, so a time is
  /// never being set on a day the sheet will not name. Dragging back down
  /// restores the grid; the line is a summary, not another control.
  Widget _compactDate(BuildContext context) {
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    final weekday = (arabic ? _weekdaysAr : _weekdaysEn)[_date.weekday - 1];
    final month = (arabic ? _monthsAr : _monthsEn)[_date.month - 1];
    final day = Numerals.digits(_date.day.toString());
    return GestureDetector(
      key: const Key('dateTimeCompactDate'),
      behavior: HitTestBehavior.opaque,
      // The date stays editable while the dial is up: tapping it opens the
      // calendar in place, and picking a day puts it back.
      onTap: () {
        AppHaptics.tap(context, HapticStrength.selection);
        setState(() => _dateOpen = true);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Ember.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Ember.line),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today_rounded,
                size: 15, color: Ember.faint),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '$weekday${arabic ? '،' : ','} $day $month',
                key: const Key('dateTimeCompactDateText'),
                style: const TextStyle(
                    color: Ember.text,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600),
              ),
            ),
            const Icon(Icons.edit_outlined, size: 14, color: Ember.faint),
          ],
        ),
      ),
    );
  }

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
          setState(() {
            _date = DateTime(_cursor.year, _cursor.month, day);
            // Opened from the compact row, the calendar folds back once a
            // day is picked, so the dial is not pushed off the screen.
            if (_tall) _dateOpen = false;
          });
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

  /// Measures the card at rest, once, from a frame it laid out at its own
  /// natural height. After that the number is the baseline for every drag.
  /// Runs after layout, never during a build: the size is not known while the
  /// frame is still being built.
  void _measureTall() {
    if (!mounted || _tallH != null || !_tall || _dragHeight != null) return;
    final h = _cardKey.currentContext?.size?.height;
    if (h == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _measureTall());
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _tallH == null) setState(() => _tallH = h);
    });
  }

  void _measureRest() {
    if (!mounted || _restH != null || _tall || _dragHeight != null) return;
    final h = _cardKey.currentContext?.size?.height;
    if (h == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _measureRest());
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _restH == null) setState(() => _restH = h);
    });
  }

  /// The card's height at rest: the measured value once there is one, and a
  /// sensible guess for the first frame.
  double _restHeight(BuildContext context) =>
      _restH ?? MediaQuery.of(context).size.height * 0.55;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final screen = MediaQuery.of(context).size;
    final hour12 = _hour % 12 == 0 ? 12 : _hour % 12;
    final minuteText = _minute.toString().padLeft(2, '0');
    final timeText =
        '${hour12.toString().padLeft(2, '0')}:$minuteText ${_hour < 12 ? l10n.picker_am : l10n.picker_pm}';
    final tallTarget = _tallH ?? screen.height * 0.82;

    return Material(
      type: MaterialType.transparency,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: AnimatedContainer(
            key: _cardKey,
            duration:
                Duration(milliseconds: _dragHeight == null ? 260 : 0),
            curve: Curves.easeOutCubic,
            // A concrete height in both states, so lifting a finger has
            // somewhere to animate to. Null only on the first frame, before
            // the rest height has been measured.
            height: _dragHeight ??
                (_restH == null ? null : (_tall ? tallTarget : _restH)),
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
              // Expanded, the card fills its height so the way out sits at the
              // foot of it instead of floating in the middle of a tall card.
              mainAxisSize: _tall ? MainAxisSize.max : MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // The header is the drag target: up grows the time area into
                // the dial, down returns it, and a tap does the same as a
                // drag for anyone who would rather not drag.
                GestureDetector(
                  key: const Key('dateTimeHeader'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    AppHaptics.tap(context, HapticStrength.selection);
                    setState(() {
                      _tall = !_tall;
                      if (!_tall) _dateOpen = false;
                    });
                  },
                  onVerticalDragUpdate: (d) {
                    final rest = _restHeight(context);
                    final current = _dragHeight ?? (_tall ? tallTarget : rest);
                    final next = (current - d.delta.dy).clamp(rest, tallTarget);
                    setState(() {
                      _dragHeight = next;
                      _dy += d.delta.dy;
                    });
                  },
                  onVerticalDragEnd: (d) {
                    final rest = _restHeight(context);
                    final at = _dragHeight ?? (_tall ? tallTarget : rest);
                    final mid = rest + (tallTarget - rest) / 2;
                    final v = d.primaryVelocity ?? 0;
                    final travelled = _dy;
                    setState(() {
                      _dragHeight = null;
                      _dy = 0;
                      // The flick decides first, so a short fast flick lands
                      // where it points; a slow drag is decided by how far it
                      // travelled, and only a downward one can close the sheet.
                      if (v < -50 || travelled < -20) {
                        _tall = true;
                      } else if (v > 50 || travelled > 20) {
                        if (_tall) {
                          _tall = false;
                          _dateOpen = false;
                        } else {
                          Navigator.of(context).maybePop();
                        }
                      } else if (at > mid) {
                        _tall = true;
                      }
                    });
                  },
                  child: Padding(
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
                          padding: const EdgeInsetsDirectional.only(
                              start: 6, bottom: 4),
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
                ),
                Flexible(
                  // Expanded, the scroll area takes the whole space between
                  // the header and the foot, so the way out is at the bottom
                  // of the card rather than floating under the content.
                  fit: _tall ? FlexFit.tight : FlexFit.loose,
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // The date, then one clock under it. Never both
                          // clocks, and nothing between them.
                          if (_tall)
                            _dateOpen
                                ? _calendar(context)
                                : _compactDate(context)
                          else
                            _calendar(context),
                          const SizedBox(height: 10),
                          if (!_tall) ...[
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: Padding(
                                padding:
                                    const EdgeInsetsDirectional.only(start: 6),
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
                            _digitalRow(l10n, hour12, showDone: true),
                          ] else if (!_digitalOpen)
                            Center(
                              child: _AnalogDial(
                                // The dial's numbers are painted, not laid
                                // out by a Text widget, so they carry the
                                // family and the fallback by hand: without the
                                // fallback the Arabic-Indic digits have no
                                // glyphs to draw.
                                numeralStyle: TextStyle(
                                    fontFamily: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.fontFamily,
                                    fontFamilyFallback: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.fontFamilyFallback),
                                hour: _hour,
                                minute: _minute,
                                onHour: (h) => _setFromDial(hour: h),
                                onMinute: (m) => _setFromDial(minute: m),
                              ),
                            )
                          else ...[
                            Center(
                              child: Text(
                                _isolate(Numerals.digits(timeText)),
                                key: const Key('dateTimeAnalogValue'),
                                textDirection: TextDirection.ltr,
                                style: const TextStyle(
                                    color: Ember.text,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.5),
                              ),
                            ),
                            const SizedBox(height: 8),
                            _digitalRow(l10n, hour12, showDone: false),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                // Expanded, the way out sits at the foot of the card, and the
                // other clock is one tap away.
                if (_tall)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                    child: Row(
                      children: [
                        EmberPill(
                          key: const Key('dateTimeToggleClock'),
                          label: _digitalOpen
                              ? _isolate(Numerals.digits(timeText))
                              : l10n.picker_timeOfDay,
                          icon: _digitalOpen
                              ? Icons.schedule_rounded
                              : Icons.keyboard_alt_outlined,
                          accent: Ember.accent,
                          onTap: () {
                            AppHaptics.tap(context, HapticStrength.selection);
                            setState(() => _digitalOpen = !_digitalOpen);
                          },
                        ),
                        const Spacer(),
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

  /// The typed hour and minute. At rest it carries the Done pill; expanded it
  /// does not, because the foot of the card holds it.
  Widget _digitalRow(AppLocalizations l10n, int hour12,
      {required bool showDone}) {
    return Row(
      textDirection: TextDirection.ltr,
      children: [
        _stepper(
          'dateTimeHour',
          hour12,
          12,
          () => _step(hours: 1),
          () => _step(hours: -1),
          (n) {
            AppHaptics.tap(context, HapticStrength.selection);
            setState(() => _hour = (n % 12) + (_hour >= 12 ? 12 : 0));
          },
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
          _minute,
          59,
          () => _step(minutes: 5),
          () => _step(minutes: -5),
          (n) {
            AppHaptics.tap(context, HapticStrength.selection);
            setState(() => _minute = n);
          },
        ),
        const SizedBox(width: 12),
        EmberPill(
          key: const Key('dateTimeMeridiem'),
          label: _hour < 12 ? l10n.picker_am : l10n.picker_pm,
          selected: true,
          accent: Ember.accent,
          onTap: _flipMeridiem,
        ),
        if (showDone) ...[
          const Spacer(),
          EmberPill(
            key: const Key('dateTimeDone'),
            label: l10n.picker_done,
            icon: Icons.check_rounded,
            selected: true,
            accent: Ember.accent,
            onTap: _popWithValue,
          ),
        ],
      ],
    );
  }
}

/// The dial. Two hands, both draggable: the short one sets the hour, the long
/// one the minute. The angle follows the finger, so the hand he drags is the
/// one he sees move.
class _AnalogDial extends StatefulWidget {
  final TextStyle numeralStyle;
  final int hour;
  final int minute;
  final void Function(int) onHour;
  final void Function(int) onMinute;
  const _AnalogDial({
    required this.numeralStyle,
    required this.hour,
    required this.minute,
    required this.onHour,
    required this.onMinute,
  });

  @override
  State<_AnalogDial> createState() => _AnalogDialState();
}

class _AnalogDialState extends State<_AnalogDial> {
  // Which hand the last drag grabbed: 'h' for the short one, 'm' for the long.
  String? _dragging;

  /// The angle of a point from the dial's centre, with twelve o'clock at zero.
  double _angle(Offset local, Size size) {
    final centre = Offset(size.width / 2, size.height / 2);
    final v = local - centre;
    var a = math.atan2(v.dx, -v.dy) * 180 / math.pi;
    if (a < 0) a += 360;
    return a;
  }

  void _handle(Offset local, Size size) {
    final a = _angle(local, size);
    if (_dragging == 'h') {
      final h = ((a / 30).round()) % 12;
      final pm = widget.hour >= 12;
      widget.onHour(pm ? (h == 0 ? 12 : h) + 12 : (h == 0 ? 12 : h) % 24);
    } else if (_dragging == 'm') {
      widget.onMinute((a / 6).round() % 60);
    }
  }

  void _pick(Offset local, Size size) {
    // Whichever hand the finger landed nearest decides which one moves.
    final a = _angle(local, size);
    final hourAngle = (widget.hour % 12) * 30.0;
    final minuteAngle = widget.minute * 6.0;
    double gap(double x, double y) {
      final d = (x - y).abs() % 360;
      return d > 180 ? 360 - d : d;
    }

    _dragging = gap(a, hourAngle) <= gap(a, minuteAngle) ? 'h' : 'm';
    _handle(local, size);
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 220,
        height: 220,
        child: LayoutBuilder(builder: (context, box) {
          final size = Size(box.maxWidth, box.maxHeight);
          return GestureDetector(
            key: const Key('dateTimeDial'),
            behavior: HitTestBehavior.opaque,
            onPanStart: (d) => _pick(d.localPosition, size),
            onPanUpdate: (d) => _handle(d.localPosition, size),
            onPanEnd: (_) => _dragging = null,
            child: CustomPaint(
              size: size,
              painter: _DialPainter(
                numeralStyle: widget.numeralStyle,
                hour: widget.hour,
                minute: widget.minute,
                accent: Ember.accent,
                face: Ember.surface,
                line: Ember.line,
                text: Ember.text,
                muted: Ember.muted,
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  final TextStyle numeralStyle;
  final int hour;
  final int minute;
  final Color accent;
  final Color face;
  final Color line;
  final Color text;
  final Color muted;
  _DialPainter({
    required this.numeralStyle,
    required this.hour,
    required this.minute,
    required this.accent,
    required this.face,
    required this.line,
    required this.text,
    required this.muted,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final centre = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 12;
    final facePaint = Paint()..color = face;
    final ringPaint = Paint()
      ..color = line
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.drawCircle(centre, radius, facePaint);
    canvas.drawCircle(centre, radius, ringPaint);

    // The twelve marks, with the hour numerals on the four quarters so the dial
    // is readable in either direction.
    for (var i = 0; i < 12; i++) {
      final a = i * 30 * math.pi / 180;
      final outer = centre + Offset(math.sin(a) * radius, -math.cos(a) * radius);
      final inner = centre +
          Offset(math.sin(a) * (radius - 8), -math.cos(a) * (radius - 8));
      canvas.drawLine(inner, outer, ringPaint);
    }

    // The four quarters are numbered, dim: an analog face with no numbers is a
    // guess about where the hand is pointing.
    for (final q in const [12, 3, 6, 9]) {
      final a = (q % 12) * 30 * math.pi / 180;
      final at = centre +
          Offset(math.sin(a) * (radius - 26), -math.cos(a) * (radius - 26));
      final tp = TextPainter(
        text: TextSpan(
          text: Numerals.digits('$q'),
          style: numeralStyle.copyWith(
              color: muted, fontSize: 12, fontWeight: FontWeight.w700),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, at - Offset(tp.width / 2, tp.height / 2));
    }

    Offset handPoint(double angleDeg, double length) {
      final a = angleDeg * math.pi / 180;
      return centre + Offset(math.sin(a) * length, -math.cos(a) * length);
    }

    final hourAngle = (hour % 12) * 30.0 + minute * 0.5;
    final minuteAngle = minute * 6.0;

    final hourPaint = Paint()
      ..color = text
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    final minutePaint = Paint()
      ..color = accent
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(centre, handPoint(hourAngle, radius * 0.5), hourPaint);
    canvas.drawLine(centre, handPoint(minuteAngle, radius * 0.78), minutePaint);
    canvas.drawCircle(centre, 4, Paint()..color = accent);
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.hour != hour || old.minute != minute;
}
