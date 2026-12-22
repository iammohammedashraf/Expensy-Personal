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
      final scheme = ColorScheme.fromSeed(
        seedColor: Ember.accent,
        brightness: Brightness.dark,
      ).copyWith(
        primary: Ember.accent,
        surface: Ember.surface,
        onSurface: Ember.text,
        surfaceContainerHigh: Ember.surfaceAlt,
        onPrimary: Ember.bg,
      );
      return MediaQuery(
        // The app is always 12-hour: the framework picker follows the phone's
        // clock setting otherwise, and a 24-hour phone would drop the period.
        data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: false),
        child: Theme(
          data: base.copyWith(
            colorScheme: scheme,
            scaffoldBackgroundColor: Ember.bg,
            dialogTheme: DialogThemeData(
              backgroundColor: Ember.surface,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(26)),
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(foregroundColor: Ember.accent),
            ),
          ),
          child: child ?? const SizedBox.shrink(),
        ),
      );
    },
  );
}
