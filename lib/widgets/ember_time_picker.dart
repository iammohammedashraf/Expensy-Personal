// lib/widgets/ember_time_picker.dart
//
// One way to choose a time, everywhere.
//
// The app had two: the entry screen's own dial sheet, which could only reach
// minutes in fives and whose typed field took no input, and Flutter's time
// picker, which the Edit screen and a few others opened bare. The framework
// picker already has everything he asked for - an hour dial, a minute dial
// that reaches every minute, the period beside the digits, a keyboard toggle
// for typing the time, Cancel and OK - so the app uses it, in the app's own
// clothes, and nothing is reimplemented.
import 'package:flutter/material.dart';

import '../theme/ember.dart';

/// The app's time picker: the framework one, themed, always 12-hour.
Future<TimeOfDay?> showEmberTimePicker(
  BuildContext context, {
  required TimeOfDay initial,
}) {
  return showTimePicker(
    context: context,
    initialTime: initial,
    builder: (ctx, child) {
      final base = Theme.of(ctx);
      // Explicit colours, not a scheme generated from the accent: a generated
      // scheme is what made the dialog a stock grey slab with a purple handle
      // in the middle of a black and ember app.
      final scheme = (base.brightness == Brightness.dark
              ? const ColorScheme.dark()
              : const ColorScheme.light())
          .copyWith(
        primary: Ember.accent,
        onPrimary: Ember.bg,
        primaryContainer: Ember.tint(Ember.accent, 0.22),
        onPrimaryContainer: Ember.accent,
        secondary: Ember.accent,
        onSecondary: Ember.bg,
        secondaryContainer: Ember.surfaceAlt,
        onSecondaryContainer: Ember.text,
        surface: Ember.surface,
        onSurface: Ember.text,
        // Every surface step the picker can reach is the app's card black:
        // a tonal step is what made it a grey slab on a black screen.
        surfaceContainerLowest: Ember.bg,
        surfaceContainerLow: Ember.surface,
        surfaceContainer: Ember.surface,
        surfaceContainerHigh: Ember.surface,
        surfaceContainerHighest: Ember.surface,
        onSurfaceVariant: Ember.muted,
        outline: Ember.line,
        outlineVariant: Ember.line,
        // No tonal elevation: a tinted surface is what turns the card black
        // into grey as the dialog lifts.
        surfaceTint: Colors.transparent,
      );
      return MediaQuery(
        // The app is always 12-hour: the framework picker follows the phone's
        // clock setting otherwise, and a 24-hour phone would drop the period.
        data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: false),
        child: Theme(
          data: base.copyWith(
            colorScheme: scheme,
            scaffoldBackgroundColor: Ember.bg,
            canvasColor: Ember.surface,
            dialogTheme: DialogThemeData(
              backgroundColor: Ember.surface,
              surfaceTintColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(26)),
            ),
            // The typed mode's cursor, selection and handle are the app's
            // colour, not Material's default purple.
            textSelectionTheme: TextSelectionThemeData(
              cursorColor: Ember.accent,
              selectionColor: Ember.tint(Ember.accent, 0.35),
              selectionHandleColor: Ember.accent,
            ),
            textButtonTheme: TextButtonThemeData(
              // Colour only: a textStyle here drops the app's font fallback
              // and the Arabic labels come out as empty boxes.
              style: TextButton.styleFrom(foregroundColor: Ember.accent),
            ),
            iconTheme: const IconThemeData(color: Ember.accent),
            timePickerTheme: TimePickerThemeData(
              backgroundColor: Ember.surface,
              dialBackgroundColor: Ember.surfaceAlt,
              dialHandColor: Ember.accent,
              dialTextColor: Ember.text,
              hourMinuteColor: Ember.surfaceAlt,
              hourMinuteTextColor: Ember.text,
              dayPeriodColor: Ember.tint(Ember.accent, 0.22),
              dayPeriodTextColor: Ember.accent,
              dayPeriodBorderSide: BorderSide(color: Ember.line),
              entryModeIconColor: Ember.accent,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(26)),
            ),
          ),
          child: child ?? const SizedBox.shrink(),
        ),
      );
    },
  );
}
