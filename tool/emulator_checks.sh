#!/usr/bin/env bash
# Runs inside the emulator job. Never prints user data: the data is throw-away.
set -u
PKG=${PKG:-com.egyqirsh}
OUT=out
mkdir -p "$OUT" screenshots_out
RESULT="$OUT/summary.txt"
: > "$RESULT"
note() { echo "$*" | tee -a "$RESULT"; echo "::notice title=emulator::$*"; [ -n "${GITHUB_STEP_SUMMARY:-}" ] && echo "- $*" >> "$GITHUB_STEP_SUMMARY"; true; }
annot() { # one multi-line annotation from a file (first 60 lines, 1500 chars)
  local body; body=$(head -60 "$2" 2>/dev/null | cut -c1-200 | head -c 1500 | sed ':a;N;$!ba;s/\n/%0A/g')
  echo "::warning title=$1::${body:-empty}"; }
shot() { adb exec-out screencap -p > "$OUT/$1.png" || true; }
NEW=$(ls apks/new/*.apk | head -1)
OLD=$(ls apks/old/*.apk 2>/dev/null | head -1 || true)
cert() { # SHA-256 of the signing certificate as Android sees it
  adb shell dumpsys package "$PKG" | grep -iE "signatures|signing" | head -3
}

adb wait-for-device
adb shell input keyevent 82 || true
adb logcat -c

if [ -n "${OLD:-}" ]; then
  note "== Upgrade check: install previous build"
  adb install -r "$OLD" >> "$RESULT" 2>&1 && note "previous APK installed" || note "FAIL: previous APK did not install"
  adb shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1
  sleep 20; shot upgrade_1_old_build
  # The old build has to be the app this one replaces: if it does not start,
  # the device is empty and nothing here is an upgrade.
  if adb shell pidof "$PKG" >/dev/null 2>&1; then note "PASS: old build running after first launch"; else note "FAIL: old build did not start, so there is nothing to upgrade from"; fi
  adb logcat -d | grep -E "FATAL EXCEPTION|flutter" | tail -15 > "$OUT/old_log_tail.txt"; annot old_log_tail "$OUT/old_log_tail.txt"
  adb root >/dev/null 2>&1; sleep 3
  adb shell "ls -R /data/data/$PKG 2>&1 | head -30" > "$OUT/data_dir.txt"; annot data_dir "$OUT/data_dir.txt"
  DB=$(adb shell "find /data/data/$PKG \\( -name '*.sqlite' -o -name '*.db' \\) 2>/dev/null | head -1" | tr -d '\r')
  note "database file found: ${DB:+yes}${DB:-no}"
  if [ -n "$DB" ]; then
    adb shell "sqlite3 '$DB' \"INSERT INTO accounts (id,name,type,balance,color_value,currency,created_at) VALUES ('emu_a1','Emulator Test','bank',1234,4280391411,'EGP','2026-01-01T00:00:00.000');\"" >> "$RESULT" 2>&1 || note "note: could not seed with sqlite3"
    BEFORE=$(adb shell "sqlite3 '$DB' \"SELECT name||':'||balance FROM accounts WHERE id='emu_a1';\"" | tr -d '\r')
    note "seeded row before upgrade: ${BEFORE:-none}"
  fi
  adb shell am force-stop "$PKG"
  note "== Install the new build over the old one"
  if adb install -r "$NEW" >> "$RESULT" 2>&1; then note "PASS: upgrade install succeeded (same signing key)"; else note "FAIL: upgrade install was refused"; fi
  adb shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1
  sleep 20; shot upgrade_2_new_build
  if [ -n "${DB:-}" ]; then
    AFTER=$(adb shell "sqlite3 '$DB' \"SELECT name||':'||balance FROM accounts WHERE id='emu_a1';\"" | tr -d '\r')
    note "seeded row after upgrade: ${AFTER:-none}"
    if [ -z "$BEFORE" ]; then
      note "CHECK: no row was seeded, so data survival is not proven"
    elif [ "$BEFORE" = "$AFTER" ]; then
      note "PASS: data survived the upgrade"
    else
      note "FAIL: the seeded row changed across the upgrade: '$BEFORE' -> '${AFTER:-gone}'"
    fi
    adb shell "sqlite3 '$DB' 'PRAGMA user_version;'" | tr -d '\r' | sed 's/^/schema version after upgrade: /' | tee -a "$RESULT"
  fi
  if adb shell pidof "$PKG" >/dev/null 2>&1; then note "PASS: app is running after upgrade"; else note "FAIL: app is not running after upgrade"; fi
  adb logcat -d | grep -A12 "FATAL EXCEPTION" | head -40 > "$OUT/upgrade_crashes.txt" || true
  adb logcat -d | grep -E "flutter|Expensy|expensy|DEBUG|Process $PKG|died|ActivityManager.*$PKG" | tail -40 > "$OUT/upgrade_log_tail.txt" || true
  annot upgrade_log_tail "$OUT/upgrade_log_tail.txt"
  annot upgrade_crashes "$OUT/upgrade_crashes.txt"
  [ -s "$OUT/upgrade_crashes.txt" ] && note "FAIL: crash lines found (see upgrade_crashes.txt)" || note "PASS: no crash in log after upgrade"
  adb uninstall "$PKG" >/dev/null 2>&1 || true
else
  note "No previous APK found, upgrade check skipped (first build or artifact expired)."
fi

note "== App tests on the emulator"
flutter drive --driver=test_driver/integration_test.dart --target=integration_test/app_flow_test.dart -d emulator-5554 --no-pub 2>&1 | tee "$OUT/flutter_drive.log" | tail -40
tail -40 "$OUT/flutter_drive.log" > "$OUT/drive_tail.txt"; annot drive_tail "$OUT/drive_tail.txt"
grep -m1 -B3 -A8 -E "SqliteException|Exception:|Error:|Failed assertion|Expected:" "$OUT/flutter_drive.log" | cut -c1-220 > "$OUT/drive_first_error.txt"; annot drive_first_error "$OUT/drive_first_error.txt"
if grep -q "All tests passed" "$OUT/flutter_drive.log"; then note "PASS: emulator app tests"; else note "FAIL: emulator app tests (see flutter_drive.log)"; fi
note "== The widgets, on the device"
# The widgets: the app writes their data and each provider draws it. It installs
# the app itself, because the app tests' driver uninstalls it when it finishes,
# and it runs before the notification check so a widget failure says so on its
# own line.
APK="$NEW" bash tool/widget_device_check.sh

note "== The notification, on the device"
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
# The permission a person would grant in the dialog. Granted here so an app
# that starts already allowed posts without a dialog, and read back so that a
# failure names the state instead of only saying it did not post. When the
# grant does not reach the app (a fresh install resets it), the loop below
# answers the dialog the way a person would: the app asks once, at launch, and
# a dialog nobody answers is the hang that cost the first two runs.
adb shell pm grant "$PKG" android.permission.POST_NOTIFICATIONS >/dev/null 2>&1 \
  && note "POST_NOTIFICATIONS granted for the check" \
  || note "CHECK: POST_NOTIFICATIONS could not be granted"
adb shell appops set "$PKG" POST_NOTIFICATION allow >/dev/null 2>&1 || true
{
  echo "== notification permission at start"
  adb shell dumpsys package "$PKG" 2>/dev/null | grep -iE 'POST_NOTIFICATION|install permissions|runtime permissions' | sed 's/^ *//' | head -12
  adb shell cmd appops get "$PKG" POST_NOTIFICATION 2>&1 | head -4
  adb shell dumpsys notification 2>/dev/null | grep -iE 'NotificationRecord|disabled|mAppOps|POST_NOTIFICATION' | head -5
} | tee -a "$RESULT" || true
adb shell input keyevent KEYCODE_HOME >/dev/null 2>&1 || true
: > "$OUT/notice_drive.log"
# Bounded: a driver that never returns must not hold the job open. The whole
# check gets eight minutes, and the wait below is capped at the same figure.
timeout 480 flutter drive --driver=test_driver/integration_test.dart \
  --target=integration_test/notification_device_test.dart \
  -d emulator-5554 --no-pub > "$OUT/notice_drive.log" 2>&1 &
DRIVE_PID=$!
POSTED=0
ANSWERED=0
for i in $(seq 1 90); do
  if grep -q "QIRSH_NOTICE_POSTED" "$OUT/notice_drive.log"; then POSTED=1; break; fi
  if ! kill -0 "$DRIVE_PID" 2>/dev/null; then break; fi
  # The drive installs the app again before it launches it, and a fresh
  # install comes back without the permission the grant above gave the
  # previous one. So the grant is repeated while the driver starts: the test
  # waits for it, and the app posts on the same allowance a person would give.
  if [ "$i" -le 30 ] && [ $(( i % 3 )) -eq 1 ]; then
    adb shell pm grant "$PKG" android.permission.POST_NOTIFICATIONS >/dev/null 2>&1 || true
    adb shell appops set "$PKG" POST_NOTIFICATION allow >/dev/null 2>&1 || true
  fi
  # The app's one system ask, answered the way a person answers it. Only while
  # the driver is still starting: after that a dump would only cost time.
  if [ "$ANSWERED" = "0" ] && [ "$i" -le 30 ] && tap_node 'permission_allow_button' notice_ui; then
    ANSWERED=1
    note "answered the notification permission dialog the way a person would"
    sleep 2
    continue
  fi
  sleep 2
done
[ "$ANSWERED" = "1" ] || note "CHECK: no permission dialog appeared (the grant was enough, or the app did not ask)"
if [ "$POSTED" = "1" ]; then
  note "PASS: the notifier posted the notice"
  adb shell dumpsys notification --noredact > "$OUT/notice_dumpsys.txt" 2>/dev/null || true
  if grep -q "Qirsh update" "$OUT/notice_dumpsys.txt"; then
    note "PASS: the shade carries the notice"
    grep -m1 "Qirsh update" "$OUT/notice_dumpsys.txt" | cut -c1-200 | tee -a "$RESULT"
  else
    note "FAIL: the shade does not carry the notice text"
  fi
  adb shell cmd statusbar expand-notifications >/dev/null 2>&1 || true
  sleep 3
  shot notice_shade
  if tap_node 'Qirsh update' shade_ui; then
    note "tapped the notice in the shade"
  else
    note "CHECK: the notice was not in the shade's hierarchy; tapping where it is drawn"
    adb shell input tap 360 300 >/dev/null 2>&1 || true
  fi
  sleep 5
  shot notice_after_tap
else
  note "FAIL: the notifier did not post (see notice_drive.log)"
  # The driver's own words go into the job output, so a failure here says where
  # it stopped instead of only that it stopped. The head says what the tool did
  # to the device before it ran (install, uninstall), the tail where it stopped.
  head -20 "$OUT/notice_drive.log" | cut -c1-200 | tee -a "$RESULT" || true
  tail -60 "$OUT/notice_drive.log" | cut -c1-220 | tee -a "$RESULT" || true
  adb shell cmd statusbar expand-notifications >/dev/null 2>&1 || true
fi
# At most five more minutes for the driver to come back after the tap; past
# that the check is a miss, not a hang.
for _ in $(seq 1 60); do
  kill -0 "$DRIVE_PID" 2>/dev/null || break
  sleep 5
done
if kill -0 "$DRIVE_PID" 2>/dev/null; then
  note "FAIL: the device driver did not return after the tap"
  kill "$DRIVE_PID" 2>/dev/null || true
fi
wait "$DRIVE_PID" 2>/dev/null || true
if grep -q "QIRSH_NOTICE_TAPPED" "$OUT/notice_drive.log"; then
  note "PASS: the tap opened the card"
else
  note "FAIL: the tap did not open the card"
fi
tail -30 "$OUT/notice_drive.log" > "$OUT/notice_drive_tail.txt"; annot notice_drive_tail "$OUT/notice_drive_tail.txt"
adb logcat -d > "$OUT/logcat.txt" || true
cat "$RESULT"
if grep -q "^FAIL" "$RESULT"; then exit 1; fi
