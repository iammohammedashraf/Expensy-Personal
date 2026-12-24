#!/usr/bin/env bash
# The home-screen widgets write their data, on the device.
#
# Three things are checked, and each of them is what the widget fix rests on:
#
#   1. the app writes the widgets' data into the storage the providers read;
#   2. Android can instantiate every provider the manifest declares, under the
#      name the app resolves (the classes live in the Kotlin namespace, not in
#      the applicationId);
#   3. each provider reads that data back and draws it, and the app's own call
#      to redraw them returns instead of throwing.
#
# The app tests' driver uninstalls the app when it finishes, so this check owns
# its own install and its own data: it installs the APK, seeds one account
# through the app's database when the image carries sqlite3, launches the app
# and reads what it wrote.
#
# What is not checked: the pixels the launcher shows. Placing a widget on the
# home screen is a launcher gesture this harness does not drive, so the
# provider's own draw is the evidence, not a screenshot of the home screen.
set -u
PKG=${PKG:-com.egyqirsh}
OUT=${OUT:-out}
RESULT="$OUT/summary.txt"
APK=${APK:-$(ls apks/new/*.apk 2>/dev/null | head -1)}
mkdir -p "$OUT"
note() { echo "$*" | tee -a "$RESULT"; echo "::notice title=emulator::$*"; [ -n "${GITHUB_STEP_SUMMARY:-}" ] && echo "- $*" >> "$GITHUB_STEP_SUMMARY"; true; }

# The Kotlin namespace the providers are declared in. Read from Gradle so the
# harness follows the source instead of restating it.
NS=$(sed -nE 's/^[[:space:]]*namespace[[:space:]]*=[[:space:]]*"([^"]+)".*/\1/p' android/app/build.gradle | head -1)
note "== The widgets, on the device"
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
DATA=""
for _ in $(seq 1 20); do
  DATA=$(prefs)
  [ -n "$DATA" ] && break
  sleep 3
done
adb shell input keyevent KEYCODE_HOME >/dev/null 2>&1 || true

# A fresh install has no accounts, so the accounts widget's payload would be an
# empty list: the write would be proven and the values would not be. Seed one
# account through the app's own database where the image carries sqlite3, so
# the data that travels is a name and a balance.
if [ -n "$(adb shell "run-as $PKG ls databases/expensy.db" 2>/dev/null | tr -d '\r')" ] \
   && adb shell 'command -v sqlite3' 2>/dev/null | grep -q sqlite3; then
  adb shell am force-stop "$PKG" >/dev/null 2>&1 || true
  if adb shell "run-as $PKG sqlite3 databases/expensy.db \"INSERT OR REPLACE INTO accounts (id,name,type,balance,currency,color_value,created_at) VALUES ('emu_w1','Emulator Widget Account','bank',1234,'EGP',4280391411,'2026-01-01T00:00:00.000');\"" >> "$RESULT" 2>&1; then
    note "seeded one account in the app's database"
    adb logcat -c
    launch
    for _ in $(seq 1 20); do
      DATA=$(prefs)
      printf '%s' "$DATA" | grep -q 'Emulator Widget Account' && break
      sleep 3
    done
    adb shell input keyevent KEYCODE_HOME >/dev/null 2>&1 || true
  else
    note "CHECK: could not seed an account; the payloads below may be empty lists"
  fi
fi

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
for provider in AccountsWidgetProvider BudgetWidgetProvider; do
  if grep -q "Qirsh widget: $provider asked to redraw" "$OUT/widget_logcat.txt"; then
    note "PASS: the app asked $provider to redraw, and the call returned"
  else
    note "FAIL: the app never asked $provider to redraw (see the flutter lines in widget_logcat.txt)"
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

# Leave the app stopped so the next check starts it its own way.
adb shell am force-stop "$PKG" >/dev/null 2>&1 || true
