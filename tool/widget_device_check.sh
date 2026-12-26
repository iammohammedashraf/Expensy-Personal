#!/usr/bin/env bash
# The home-screen widgets write their data, draw it, and are photographed on the
# home screen.
#
# Four things are checked, and each of them is what the widget fix rests on:
#
#   1. the app writes the widgets' data into the storage the providers read;
#   2. Android can instantiate every provider the manifest declares, under the
#      name the app resolves (the classes live in the Kotlin namespace, not in
#      the applicationId);
#   3. each provider reads that data back and draws it, and the app's own call
#      to redraw them returns instead of throwing;
#   4. the widget itself, pinned to the home screen the way a person pins it,
#      draws the seeded account: a frame of the home screen, not a test that
#      says the code was called.
#
# The app tests' driver uninstalls the app when it finishes, so this check owns
# its own install, its own data and its own frame.
set -u
PKG=${PKG:-com.egyqirsh}
OUT=${OUT:-out}
RESULT="$OUT/summary.txt"
APK=${APK:-$(ls apks/new/*.apk 2>/dev/null | head -1)}
mkdir -p "$OUT"
note() { echo "$*" | tee -a "$RESULT"; echo "::notice title=emulator::$*"; [ -n "${GITHUB_STEP_SUMMARY:-}" ] && echo "- $*" >> "$GITHUB_STEP_SUMMARY"; true; }
shot() { adb exec-out screencap -p > "$OUT/$1.png" || true; }

# Tap the centre of the first node whose dump line contains the given text, and
# return non-zero when there is none. uiautomator writes one long XML line, so
# the dump is split back into nodes before it is searched.
tap_node() { # $1 = text or resource id to look for, $2 = name for the dump
  local dump="/sdcard/$2.xml" xml="$OUT/$2.xml" b
  adb shell uiautomator dump "$dump" >/dev/null 2>&1 || return 1
  adb shell cat "$dump" 2>/dev/null > "$xml" || return 1
  b=$(sed 's/<node/\n<node/g' "$xml" 2>/dev/null | grep -m1 "$1" \
        | sed -nE 's/.*bounds="\[([0-9]+),([0-9]+)\]\[([0-9]+),([0-9]+)\]".*/\1 \2 \3 \4/p')
  [ -n "$b" ] || return 1
  set -- $b
  adb shell input tap $(( ($1 + $3) / 2 )) $(( ($2 + $4) / 2 )) >/dev/null 2>&1
}

# The Kotlin namespace the providers are declared in. Read from Gradle so the
# harness follows the source instead of restating it.
NS=$(sed -nE 's/^[[:space:]]*namespace[[:space:]]*=[[:space:]]*"([^"]+)".*/\1/p' android/app/build.gradle | head -1)
note "== Widget providers: a smoke check, not a claim that widgets work"
note "widget providers are declared in: ${NS:-NOT FOUND}"

prefs() { adb shell "run-as $PKG cat shared_prefs/HomeWidgetPreferences.xml" 2>/dev/null | tr -d '\r'; }
launch() { adb shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1; }

if [ -z "$(adb shell pm path "$PKG" 2>/dev/null | tr -d '\r')" ]; then
  if [ -n "${APK:-}" ] && adb install -r "$APK" >> "$RESULT" 2>&1; then
    note "the app tests had left the app uninstalled; installed $(basename "$APK") for this check"
  else
    note "FAIL: the app is not installed and could not be installed"
    exit 0
  fi
else
  note "the app is already installed"
fi

adb logcat -c
launch
# Both keys, not just the first one: the app writes the accounts payload and
# then the budgets payload, and a read that stops at the first non-empty file
# catches the gap between them.
DATA=""
for _ in $(seq 1 20); do
  DATA=$(prefs)
  if printf '%s' "$DATA" | grep -q 'name="accounts_widget_data"' \
     && printf '%s' "$DATA" | grep -q 'name="budget_widget_data"'; then
    break
  fi
  sleep 3
done
adb shell input keyevent KEYCODE_HOME >/dev/null 2>&1 || true

if [ -z "$DATA" ]; then
  note "FAIL: the app wrote no widget data (shared_prefs/HomeWidgetPreferences.xml is missing or unreadable)"
else
  printf '%s\n' "$DATA" > "$OUT/widget_prefs.xml"
  for key in accounts_widget_data budget_widget_data; do
    VALUE=$(printf '%s' "$DATA" | grep -o "name=\"$key\">[^<]*" | sed "s/^name=\"$key\">//" | head -c 300)
    if printf '%s' "$DATA" | grep -q "name=\"$key\""; then
      note "PASS: the app wrote $key: ${VALUE:-<empty>}"
    else
      note "FAIL: $key is not in the app's widget storage"
    fi
  done
fi

# Each provider, asked to draw the way the launcher's update asks it. An
# explicit broadcast reaches the class the manifest declares, so a name that
# does not resolve fails here instead of being caught and forgotten in Dart.
for provider in AccountsWidgetProvider BudgetWidgetProvider QuickAddWidgetProvider AddTransactionWidgetProvider; do
  OUT_B=$(adb shell am broadcast -n "$PKG/$NS.$provider" \
    -a android.appwidget.action.APPWIDGET_UPDATE --eia appWidgetIds 1 2>&1 | tr -d '\r')
  echo "$OUT_B" > "$OUT/widget_broadcast_$provider.txt"
  if printf '%s' "$OUT_B" | grep -q 'Broadcast completed'; then
    note "PASS: $NS.$provider was asked to draw"
  else
    note "FAIL: $NS.$provider could not be reached: $(printf '%s' "$OUT_B" | tr '\n' ' ' | cut -c1-200)"
  fi
done

sleep 4
adb logcat -d > "$OUT/widget_logcat.txt" || true
for provider in AccountsWidgetProvider BudgetWidgetProvider; do
  LINE=$(grep -m1 "QirshWidget.*$provider" "$OUT/widget_logcat.txt" | tr -d '\r')
  if [ -n "$LINE" ]; then
    note "PASS: $provider ran and read the written data: ${LINE#*: }"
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
if grep -qE 'Unable to start receiver|ClassNotFoundException' "$OUT/widget_logcat.txt"; then
  note "FAIL: a provider broadcast was not delivered to its class:"
  grep -m2 -E 'Unable to start receiver|ClassNotFoundException' "$OUT/widget_logcat.txt" | tr -d '\r' | cut -c1-220 | tee -a "$RESULT"
else
  note "PASS: every provider broadcast reached its class"
fi

# The frame: the widget itself, pinned to the home screen the way a person pins
# it, drawing the account the pin test seeds.
adb shell input keyevent KEYCODE_HOME >/dev/null 2>&1 || true
: > "$OUT/widget_pin_drive.log"
timeout 300 flutter drive --driver=test_driver/integration_test.dart \
  --target=integration_test/widget_pin_test.dart -d emulator-5554 --no-pub \
  > "$OUT/widget_pin_drive.log" 2>&1 &
PIN_PID=$!
REQUESTED=0
for _ in $(seq 1 90); do
  if grep -q 'QIRSH_WIDGET_PIN_REQUESTED' "$OUT/widget_pin_drive.log"; then REQUESTED=1; break; fi
  kill -0 "$PIN_PID" 2>/dev/null || break
  sleep 2
done
if [ "$REQUESTED" != "1" ]; then
  note "FAIL: the app never asked the launcher to pin the accounts widget (see widget_pin_drive.log)"
  tail -20 "$OUT/widget_pin_drive.log" | cut -c1-200 | tee -a "$RESULT" || true
else
  note "PASS: the app asked the launcher to pin the accounts widget"
  # The launcher's own dialog: one tap places each widget, and that tap is the
  # whole difference between a frame of the widgets and a frame of an empty
  # home screen. Its button says "Add to home screen"; the other two are there
  # for launchers that word it differently. Two widgets are pinned, so the loop
  # keeps answering until the second dialog has been answered too.
  ANSWERS=0
  for _ in $(seq 1 26); do
    if tap_node 'text="Add to home screen"' widget_pin_ui \
       || tap_node 'text="Add automatically"' widget_pin_ui \
       || tap_node 'text="Add"' widget_pin_ui; then
      ANSWERS=$((ANSWERS + 1))
      note "answered the launcher's pin dialog ($ANSWERS)"
      sleep 4
    fi
    [ "$ANSWERS" -ge 2 ] && break
    sleep 2
  done
  if [ "$ANSWERS" -lt 2 ]; then
    note "FAIL: the launcher's pin dialog was answered $ANSWERS time(s); the dump is in widget_pin_ui.xml"
  fi
  sleep 8
  adb shell input keyevent KEYCODE_HOME >/dev/null 2>&1 || true
  sleep 8
  shot widget_home
  # The second widget may sit on the next page, so both pages are kept.
  adb shell input swipe 900 900 120 900 250 >/dev/null 2>&1 || true
  sleep 4
  shot widget_home_2
  adb shell input swipe 120 900 900 900 250 >/dev/null 2>&1 || true
  sleep 3
  adb shell dumpsys appwidget > "$OUT/widget_dumpsys.txt" 2>/dev/null || true
  # A bound widget is an entry under "Widgets:", not the provider listing: the
  # listing names every provider the app declares whether or not one is on the
  # home screen, and a check that accepted it passed on an empty home screen.
  awk '/^Widgets:/{f=1;next} /^Hosts:/{f=0} f' "$OUT/widget_dumpsys.txt" > "$OUT/widget_bound.txt" 2>/dev/null || true
  for provider in AccountsWidgetProvider BudgetWidgetProvider; do
    if grep -q "$provider" "$OUT/widget_bound.txt"; then
      note "PASS: the launcher holds a bound $NS.$provider"
    else
      note "FAIL: no bound $NS.$provider in the launcher's widget state"
    fi
  done
  head -12 "$OUT/widget_bound.txt" | tee -a "$RESULT" || true
  # What the widget was drawn from, read while the app is still installed.
  DATA2=$(prefs)
  if printf '%s' "$DATA2" | grep -q 'Emulator Widget Account'; then
    note "PASS: the widget data carries the seeded account: $(printf '%s' "$DATA2" | grep -o 'name="accounts_widget_data">[^<]*' | head -c 200)"
  else
    note "FAIL: the widget data does not carry the seeded account"
  fi
  adb logcat -d > "$OUT/widget_frame_logcat.txt" || true
  # The widget on the home screen draws from the data the app wrote: this line
  # is the provider saying it drew the seeded account, and it is the one thing
  # the frame cannot show a reader on its own.
  if grep -q 'AccountsWidgetProvider: drew 1 of 1 accounts' "$OUT/widget_frame_logcat.txt"; then
    note "PASS: the accounts widget on the home screen drew the seeded account"
  else
    note "FAIL: the accounts widget on the home screen logged no draw of the seeded account"
  fi
  if grep -q 'BudgetWidgetProvider: drew 1 of 1 budgets' "$OUT/widget_frame_logcat.txt"; then
    note "PASS: the budgets widget on the home screen drew the seeded budget"
  else
    note "FAIL: the budgets widget on the home screen logged no draw of the seeded budget"
  fi
  grep -m2 'QirshWidget.*AccountsWidgetProvider' "$OUT/widget_frame_logcat.txt" | tr -d '\r' | cut -c1-200 | tee -a "$RESULT" || true
fi

# Let the pin test finish on its own; the driver uninstalls the app when it
# ends, which also takes the widget off the home screen. The frame above is
# already taken.
for _ in $(seq 1 60); do
  kill -0 "$PIN_PID" 2>/dev/null || break
  sleep 5
done
kill "$PIN_PID" 2>/dev/null || true
wait "$PIN_PID" 2>/dev/null || true

# Leave the app stopped so the next check starts it its own way.
adb shell am force-stop "$PKG" >/dev/null 2>&1 || true
