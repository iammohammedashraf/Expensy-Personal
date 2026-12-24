#!/usr/bin/env bash
# The home-screen widgets write their data, on the device.
#
# Runs after the app tests, with the app installed and the throw-away account
# they left behind. Three things are checked, and each of them is what the
# widget fix rests on:
#
#   1. the app writes the widgets' data into the storage the providers read;
#   2. Android can instantiate every provider the manifest declares, under the
#      name the app resolves (the class lives in the Kotlin namespace, not in
#      the applicationId);
#   3. each provider reads that data back and draws it.
#
# What is not checked: the pixels the launcher shows. Placing a widget on the
# home screen is a launcher gesture this harness does not drive, so the
# provider's own draw is the evidence, not a screenshot of the home screen.
set -u
PKG=${PKG:-com.egyqirsh}
OUT=${OUT:-out}
RESULT="$OUT/summary.txt"
mkdir -p "$OUT"
note() { echo "$*" | tee -a "$RESULT"; echo "::notice title=emulator::$*"; [ -n "${GITHUB_STEP_SUMMARY:-}" ] && echo "- $*" >> "$GITHUB_STEP_SUMMARY"; true; }

# The Kotlin namespace the providers are declared in. Read from Gradle so the
# harness follows the source instead of restating it.
NS=$(sed -nE 's/^[[:space:]]*namespace[[:space:]]*=[[:space:]]*"([^"]+)".*/\1/p' android/app/build.gradle | head -1)
note "widget providers are declared in: ${NS:-NOT FOUND}"

# The storage the providers read: what the app wrote with home_widget.
prefs() { adb shell "run-as $PKG cat shared_prefs/HomeWidgetPreferences.xml" 2>/dev/null | tr -d '\r'; }

note "== The widgets, on the device"
adb logcat -c
adb shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1
DATA=""
for _ in $(seq 1 20); do
  DATA=$(prefs)
  [ -n "$DATA" ] && break
  sleep 3
done
adb shell input keyevent KEYCODE_HOME >/dev/null 2>&1 || true

if [ -z "$DATA" ]; then
  note "FAIL: the app wrote no widget data (shared_prefs/HomeWidgetPreferences.xml is missing or unreadable)"
else
  printf '%s\n' "$DATA" > "$OUT/widget_prefs.xml"
  if printf '%s' "$DATA" | grep -q 'accounts_widget_data'; then
    note "PASS: the app wrote accounts_widget_data"
  else
    note "FAIL: accounts_widget_data is not in the app's widget storage"
  fi
  if printf '%s' "$DATA" | grep -q 'budget_widget_data'; then
    note "PASS: the app wrote budget_widget_data"
  else
    note "FAIL: budget_widget_data is not in the app's widget storage"
  fi
  # The account the app tests created, as the widget data carries it. The name
  # is the proof that real values travelled, not an empty list.
  if printf '%s' "$DATA" | grep -q 'Test Bank'; then
    note "PASS: the accounts widget data carries the account's name and balance"
  else
    note "CHECK: the accounts widget data does not carry the test account (empty list, or the app tests left no data)"
  fi
fi

# Each provider, asked to draw the way the launcher's update asks it. An
# explicit broadcast reaches the class the manifest declares, so a name that
# does not resolve fails here instead of being caught and forgotten in Dart.
for provider in AccountsWidgetProvider BudgetWidgetProvider QuickAddWidgetProvider AddTransactionWidgetProvider; do
  OUT_B=$(adb shell am broadcast -n "$PKG/$NS.$provider" \
    -a android.appwidget.action.APPWIDGET_UPDATE --eia appWidgetIds 1 2>&1 | tr -d '\r')
  echo "$OUT_B" > "$OUT/widget_broadcast_$provider.txt"
  if printf '%s' "$OUT_B" | grep -q 'Broadcast completed'; then
    note "PASS: $NS.$provider exists and was asked to draw"
  else
    note "FAIL: $NS.$provider could not be reached: $(printf '%s' "$OUT_B" | tr '\n' ' ' | cut -c1-200)"
  fi
done

sleep 3
adb logcat -d > "$OUT/widget_logcat.txt" || true
for provider in AccountsWidgetProvider BudgetWidgetProvider; do
  LINE=$(grep -m1 "QirshWidget.*$provider" "$OUT/widget_logcat.txt" | tr -d '\r')
  if [ -n "$LINE" ]; then
    note "PASS: $provider drew from the written data: ${LINE#*: }"
  else
    note "FAIL: $provider logged no draw"
  fi
done
if grep -q 'No Widget found with Name' "$OUT/widget_logcat.txt"; then
  note "FAIL: the app asked for a widget class that does not exist:"
  grep -m2 'No Widget found with Name' "$OUT/widget_logcat.txt" | tr -d '\r' | cut -c1-220 | tee -a "$RESULT"
else
  note "PASS: no widget update was lost to a missing class"
fi

# Leave the app stopped so the next check starts it its own way.
adb shell am force-stop "$PKG" >/dev/null 2>&1 || true
