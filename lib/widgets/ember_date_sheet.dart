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


/// Keeps the typed field to digits and one colon, and never longer than HH:MM.
class _TimeTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length > 4) return oldValue;
    final text = digits.length <= 2
        ? digits
        : '${digits.substring(0, 2)}:${digits.substring(2)}';
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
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

  /// 0 is the date step, 1 is the time step. He described a flow, not a
  /// draggable sheet: the date first, Next, then the time.
  int _step = 0;

  /// The typed time, kept in step with the dial in both directions.
  late final TextEditingController _timeCtrl;

  @override
  void initState() {
    super.initState();
    _date = DateTime(
        widget.initial.year, widget.initial.month, widget.initial.day);
    _cursor = DateTime(_date.year, _date.month, 1);
    _hour = widget.initial.hour;
    _minute = widget.initial.minute;
    _timeCtrl = TextEditingController(
        text: '${_hour.toString().padLeft(2, '0')}:'
            '${_minute.toString().padLeft(2, '0')}');
  }

  @override
  void dispose() {
    _timeCtrl.dispose();
    super.dispose();
  }

  /// Reads the typed value into the same hour and minute the dial moves.
  void _readTypedTime(String raw) {
    final m = RegExp(r'^(\d{1,2}):?(\d{0,2})$').firstMatch(raw.trim());
    if (m == null) return;
    final h = int.tryParse(m.group(1) ?? '');
    final mi = int.tryParse(m.group(2) ?? '');
    if (h == null || h > 23) return;
    if (mi != null && mi > 59) return;
    setState(() {
      _hour = h;
      if (mi != null) _minute = mi;
    });
  }

  /// Writes the hour and minute back into the typed field when the dial moved.
  void _syncTyped() {
    final text = '${_hour.toString().padLeft(2, '0')}:'
        '${_minute.toString().padLeft(2, '0')}';
    if (_timeCtrl.text == text) return;
    _timeCtrl.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  /// The dial writes back into the same two numbers the digital steppers use,
  /// so the two halves of this sheet can never disagree.
  void _setFromDial({int? hour, int? minute}) {
    setState(() {
      if (hour != null) _hour = hour % 24;
      if (minute != null) _minute = minute % 60;
      _syncTyped();
    });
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
                          key: const ValueKey('timeStep'),
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                          child: _timeStep(context, l10n),
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  child: Row(
                    children: [
                      if (_step == 1)
                        EmberPill(
                          key: const Key('dateTimeBack'),
                          label: '',
                          icon: Icons.chevron_left_rounded,
                          accent: Ember.accent,
                          onTap: () {
                            AppHaptics.tap(context, HapticStrength.selection);
                            setState(() => _step = 0);
                          },
                        ),
                      const Spacer(),
                      if (_step == 0)
                        EmberPill(
                          key: const Key('dateTimeNext'),
                          label: l10n.picker_next,
                          icon: Icons.chevron_right_rounded,
                          selected: true,
                          accent: Ember.accent,
                          onTap: () {
                            AppHaptics.tap(context, HapticStrength.selection);
                            setState(() => _step = 1);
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

  /// The time step: the typed time above the dial, the dial under it. Typing
  /// and dragging write into the same two numbers, so whichever he touched
  /// last is the one both show.
  Widget _timeStep(BuildContext context, AppLocalizations l10n) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: SizedBox(
            width: 150,
            child: TextFormField(
              key: const Key('dateTimeTypeField'),
              controller: _timeCtrl,
              textAlign: TextAlign.center,
              textDirection: TextDirection.ltr,
              keyboardType: TextInputType.datetime,
              inputFormatters: [_TimeTextFormatter()],
              style: const TextStyle(
                  color: Ember.text,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5),
              decoration: const InputDecoration(
                isDense: true,
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 4),
              ),
              onChanged: _readTypedTime,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Center(
          child: _AnalogDial(
            numeralStyle: TextStyle(
                fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
                fontFamilyFallback:
                    Theme.of(context).textTheme.bodyMedium?.fontFamilyFallback),
            hour: _hour,
            minute: _minute,
            onHour: (h) => _setFromDial(hour: h),
            onMinute: (m) => _setFromDial(minute: m),
          ),
        ),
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
