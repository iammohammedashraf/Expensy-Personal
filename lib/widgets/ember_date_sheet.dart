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

  /// Which of the two numbers the dial is setting. Tapping the hour or the
  /// minute in the digital line switches it; choosing a number never moves it.
  _DialMode _active = _DialMode.hour;

  _DialMode get _dialMode => _active;

  /// The app is always 12-hour: the hour segment reads 1..12 and the period
  /// sits beside it. The stored hour stays 0..23, so the dial, the save and
  /// every other screen keep one number.
  bool get _isPm => _hour >= 12;
  int get _hour12 {
    final h = _hour % 12;
    return h == 0 ? 12 : h;
  }

  String get _hour12Text => _hour12.toString().padLeft(2, '0');

  /// Flips the period without touching the hour on the face: 7 stays 7, the
  /// morning becomes the evening, and the ring and the hand are redrawn from
  /// the same numbers.
  void _togglePeriod() {
    AppHaptics.tap(context, HapticStrength.selection);
    setState(() {
      _hour = _isPm ? _hour - 12 : _hour + 12;
      _syncTyped();
    });
  }

  /// 0 is the date step, 1 is the time step. He described a flow, not a
  /// draggable sheet: the date first, Next, then the time.
  int _step = 0;

  /// The typed time, kept in step with the dial in both directions. One
  /// controller per segment: the active segment is the field.
  /// One focus node per segment. Tapping a segment switches which one is
  /// being set, and the node is what makes the keyboard type into the field
  /// that is on screen rather than into the one that was just rebuilt away.
  final FocusNode _hourFocus = FocusNode();
  final FocusNode _minuteFocus = FocusNode();
  late final TextEditingController _timeCtrl;
  late final TextEditingController _hourCtrl;
  late final TextEditingController _minuteCtrl;

  /// Puts the caret on the segment he tapped and selects what is there, so
  /// the first digit he types replaces the old value instead of being refused
  /// by the two-digit limit.
  void _focusSegment(_DialMode which) {
    final node = which == _DialMode.hour ? _hourFocus : _minuteFocus;
    final ctrl = which == _DialMode.hour ? _hourCtrl : _minuteCtrl;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      node.requestFocus();
      ctrl.selection =
          TextSelection(baseOffset: 0, extentOffset: ctrl.text.length);
    });
  }

  /// Reads a typed segment into the same numbers the dial draws.
  void _readSegment(_DialMode which, String raw) {
    final ctrl = which == _DialMode.hour ? _hourCtrl : _minuteCtrl;
    // An empty field is a field he is about to type into: leave it empty.
    if (raw.isEmpty) return;
    final n = int.tryParse(raw);
    final max = which == _DialMode.hour ? 12 : 59;
    if (n == null || n < 1 || n > max) {
      // 70 minutes is not a time. The number he already had stays, and the
      // field is put back to it rather than left showing a value that was
      // refused.
      setState(() {
        final keep = which == _DialMode.hour ? _hour12Text : _minuteText;
        ctrl.value = TextEditingValue(
            text: keep,
            selection: TextSelection.collapsed(offset: keep.length));
      });
      return;
    }
    setState(() {
      if (which == _DialMode.hour) {
        _hour = (n % 12) + (_isPm ? 12 : 0);
      } else {
        _minute = n;
      }
      _syncTyped(skip: which);
    });
  }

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
    _hourFocus.dispose();
    _minuteFocus.dispose();
    _hourCtrl.dispose();
    _minuteCtrl.dispose();
    _timeCtrl.dispose();
    super.dispose();
  }

  /// Writes the hour and minute back into the typed field when the dial moved.
  void _syncTyped({_DialMode? skip}) {
    final text = '${_hour.toString().padLeft(2, '0')}:'
        '${_minute.toString().padLeft(2, '0')}';
    final hh = _hour12Text;
    final mm = _minuteText;
    if (skip == _DialMode.hour) {
      // The hour field is the one he is typing into: writing a padded value
      // back would eat his next digit.
    } else if (_hourCtrl.text != hh) {
      _hourCtrl.value = TextEditingValue(
          text: hh, selection: TextSelection.collapsed(offset: hh.length));
    }
    if (skip != _DialMode.minute && _minuteCtrl.text != mm) {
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
                            setState(() {
                              _step -= 1;
                              _active = _DialMode.hour;
                            });
                          },
                        ),
                      const Spacer(),
                      if (_step < 2)
                        EmberPill(
                          key: const Key('dateTimeNext'),
                          label: l10n.picker_next,
                          icon: Icons.chevron_right_rounded,
                          selected: true,
                          accent: Ember.accent,
                          onTap: () {
                            AppHaptics.tap(context, HapticStrength.selection);
                            setState(() {
                              _step += 1;
                              // The step and the field move together, so the
                              // ring always matches the number he is setting.
                              _active = _step == 2
                                  ? _DialMode.minute
                                  : _DialMode.hour;
                            });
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
  /// One number in the digital line, in the accent when it is the one the dial
  /// is setting.
  Widget _segment(String keyName, _DialMode which, String text) {
    final active = _active == which;
    return GestureDetector(
      key: Key(keyName),
      behavior: HitTestBehavior.opaque,
      onTap: () {
        AppHaptics.tap(context, HapticStrength.selection);
        setState(() => _active = which);
        _focusSegment(which);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
        decoration: BoxDecoration(
          color: active ? Ember.accent : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        // The active segment is the one he types into: one place for the
        // value, not a display and a field saying the same thing twice.
        child: active
            ? SizedBox(
                width: 46,
                child: TextFormField(
                  key: Key('${keyName}Field'),
                  controller: which == _DialMode.hour ? _hourCtrl : _minuteCtrl,
                  focusNode:
                      which == _DialMode.hour ? _hourFocus : _minuteFocus,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.ltr,
                  keyboardType: TextInputType.number,
                  // No selection handles: the teardrop under the block was
                  // the field's own handle, showing when nothing was selected.
                  enableInteractiveSelection: false,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(2),
                  ],
                  style: TextStyle(
                      color: Ember.bg,
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5),
                  decoration: const InputDecoration(
                    isDense: true,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                  onChanged: (v) => _readSegment(which, v),
                  onTap: () => _focusSegment(which),
                  onFieldSubmitted: (_) => _syncTyped(),
                ),
              )
            : Text(
                Numerals.digits(text),
                textDirection: TextDirection.ltr,
                style: TextStyle(
                    color: Ember.text,
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5),
              ),
      ),
    );
  }

  /// AM / PM, in the app's own language, beside the time. It is a control,
  /// not a label: tapping it flips the period the hour belongs to.
  Widget _periodPill(AppLocalizations l10n) {
    return GestureDetector(
      key: const Key('dateTimePeriod'),
      behavior: HitTestBehavior.opaque,
      onTap: _togglePeriod,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: Ember.tint(Ember.accent, 0.14),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: Ember.tint(Ember.accent, 0.34)),
        ),
        child: Text(
          _isPm ? l10n.picker_periodPm : l10n.picker_periodAm,
          style: const TextStyle(
            color: Ember.accent,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }

  Widget _timeStep(BuildContext context, AppLocalizations l10n) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The digital line is two segments: the hour and the minute. The one
        // being set is the one in the accent block, and tapping the other
        // switches to it - the reversible way to move between them.
        Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // A slot on each side, so the period has its place before it is
              // read and the hour and minute never shift when it changes.
              const SizedBox(width: 52),
              _segment('dateTimeHourSegment', _DialMode.hour, _hour12Text),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(':',
                    style: TextStyle(
                        color: Ember.muted,
                        fontSize: 28,
                        fontWeight: FontWeight.w800)),
              ),
              _segment('dateTimeMinuteSegment', _DialMode.minute,
                  _minute.toString().padLeft(2, '0')),
              SizedBox(
                width: 52,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: _periodPill(l10n),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        const SizedBox(height: 4),
        Center(
          child: AnimatedScale(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            scale: 1.0,
            // The two rings hold different numbers, so the change between them
            // fades rather than swapping in one frame.
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: _AnalogDial(
                key: ValueKey(_dialMode),
              numeralStyle: TextStyle(
                  fontFamily:
                      Theme.of(context).textTheme.bodyMedium?.fontFamily,
                  fontFamilyFallback:
                      Theme.of(context).textTheme.bodyMedium?.fontFamilyFallback),
              hour: _hour,
              minute: _minute,
              mode: _dialMode,
              onTapDial: () {},
              onPickHour: (h) {
                AppHaptics.tap(context, HapticStrength.selection);
                setState(() {
                  final pm = _hour >= 12;
                  _hour = pm ? (h == 12 ? 12 : h) + 12 : (h == 12 ? 0 : h);
                  _syncTyped();
                });
              },
              onPickMinute: (m) {
                AppHaptics.tap(context, HapticStrength.selection);
                setState(() {
                  _minute = m % 60;
                  _syncTyped();
                });
              },
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The dial. Two hands, both draggable: the short one sets the hour, the long
/// one the minute. The angle follows the finger, so the hand he drags is the
/// one he sees move.
/// Which numbers the dial is showing.
enum _DialMode { idle, hour, minute }

class _AnalogDial extends StatefulWidget {
  final TextStyle numeralStyle;
  final int hour;
  final int minute;
  final _DialMode mode;
  final VoidCallback onTapDial;
  final void Function(int) onPickHour;
  final void Function(int) onPickMinute;
  const _AnalogDial({
    super.key,
    required this.numeralStyle,
    required this.hour,
    required this.minute,
    required this.mode,
    required this.onTapDial,
    required this.onPickHour,
    required this.onPickMinute,
  });

  @override
  State<_AnalogDial> createState() => _AnalogDialState();
}

class _AnalogDialState extends State<_AnalogDial> {
  /// The angle the finger is at while it is down, in degrees from twelve.
  /// Null when nothing is being dragged, and then the handle sits on the
  /// value. Keeping it means the handle follows the touch instead of jumping
  /// from number to number as it passes them; the value it reports is the
  /// nearest one, and on release the handle settles onto it.
  double? _dragAngle;

  double _angle(Offset local, Size size) {
    final centre = Offset(size.width / 2, size.height / 2);
    final v = local - centre;
    var a = math.atan2(v.dx, -v.dy) * 180 / math.pi;
    if (a < 0) a += 360;
    return a;
  }

  int _valueFor(double angle) {
    if (widget.mode == _DialMode.minute) {
      // A minute ring is 60 wide, not 12: rounding to thirty degrees is what
      // made 07 or 23 unreachable by touch.
      return ((angle / 6).round()) % 60;
    }
    final n = ((angle / 30).round()) % 12;
    return n == 0 ? 12 : n;
  }

  void _apply(double angle) {
    final v = _valueFor(angle);
    if (widget.mode == _DialMode.minute) {
      widget.onPickMinute(v % 60);
    } else {
      widget.onPickHour(v);
    }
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
            onTapUp: (d) {
              if (widget.mode == _DialMode.idle) {
                widget.onTapDial();
                return;
              }
              _apply(_angle(d.localPosition, size));
            },
            onPanStart: (d) {
              final a = _angle(d.localPosition, size);
              setState(() => _dragAngle = a);
              _apply(a);
            },
            onPanUpdate: (d) {
              final a = _angle(d.localPosition, size);
              setState(() => _dragAngle = a);
              _apply(a);
            },
            onPanEnd: (_) => setState(() => _dragAngle = null),
            child: CustomPaint(
              size: size,
              painter: _DialPainter(
                numeralStyle: widget.numeralStyle,
                hour: widget.hour,
                minute: widget.minute,
                mode: widget.mode,
                dragAngle: _dragAngle,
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
  final _DialMode mode;
  final double? dragAngle;
  final Color accent;
  final Color face;
  final Color line;
  final Color text;
  final Color muted;
  _DialPainter({
    required this.numeralStyle,
    required this.hour,
    required this.minute,
    required this.mode,
    this.dragAngle,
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
    // One colour for the choice: the ring, the active number and the hand are
    // the same accent, so the face says one thing rather than three.
    final ringPaint = Paint()
      ..color = accent.withValues(alpha: 0.30)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    final tickPaint = Paint()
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
      canvas.drawLine(inner, outer, tickPaint);
    }

    // Idle, only the quarters are numbered, dim: a face with no numbers is a
    // guess about where the hand is pointing. The hour ring shows all twelve;
    // the minute ring shows them in fives, as he described.
    if (mode == _DialMode.idle) {
      for (final q in const [12, 3, 6, 9]) {
        _number(canvas, centre, radius, q * 30, q, muted, 12, false);
      }
    } else if (mode == _DialMode.hour) {
      for (var i = 1; i <= 12; i++) {
        _number(
            canvas, centre, radius, i * 30, i, text, 14, i % 12 == hour % 12);
      }
    } else {
      for (var i = 1; i <= 12; i++) {
        _number(
            canvas, centre, radius, i * 30, i * 5, text, 13, i * 5 == minute);
      }
    }

    Offset handPoint(double angleDeg, double length) {
      final a = angleDeg * math.pi / 180;
      return centre + Offset(math.sin(a) * length, -math.cos(a) * length);
    }

    final hourAngle = (hour % 12) * 30.0 + minute * 0.5;
    final minuteAngle = minute * 6.0;

    final hourPaint = Paint()
      ..color = accent
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    final minutePaint = Paint()
      ..color = accent
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    // One hand at a time while choosing: the hour ring shows the hour hand,
    // the minute ring the minute hand. Two full-strength hands over a ring of
    // numbers read as two answers, and the long one covers a label.
    final drawnHour =
        mode == _DialMode.hour && dragAngle != null ? dragAngle! : hourAngle;
    final drawnMinute =
        mode == _DialMode.minute && dragAngle != null ? dragAngle! : minuteAngle;
    if (mode != _DialMode.minute) {
      canvas.drawLine(centre, handPoint(drawnHour, radius * 0.44), hourPaint);
    }
    if (mode != _DialMode.hour) {
      canvas.drawLine(
          centre, handPoint(drawnMinute, radius * 0.64), minutePaint);
    }
    // No handle on the end of the hand: a filled circle sitting on the
    // number hid the value it was choosing. The hand itself is the pointer,
    // and the pivot at the centre is the only other mark.
    canvas.drawCircle(centre, 6, Paint()..color = accent);
  }

  /// One number on the face, the chosen one in the accent so the choice is
  /// visible before it lands.
  void _number(Canvas canvas, Offset centre, double radius, double angleDeg,
      int label, Color color, double size, bool active) {
    final a = angleDeg * math.pi / 180;
    final at = centre +
        Offset(math.sin(a) * (radius - 20), -math.cos(a) * (radius - 20));
    final tp = TextPainter(
      text: TextSpan(
        text: Numerals.digits(label == 0 ? '60' : '$label'),
        style: numeralStyle.copyWith(
            color: active ? accent : color,
            fontSize: size,
            fontWeight: active ? FontWeight.w800 : FontWeight.w700),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, at - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.hour != hour ||
      old.minute != minute ||
      old.mode != mode ||
      old.dragAngle != dragAngle;
}
