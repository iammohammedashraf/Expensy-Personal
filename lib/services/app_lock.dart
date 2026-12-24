// note: The app lock: one four-digit PIN, hashed with a per-install salt, kept
// in this install and never written into a backup. AppProvider configures it
// from AppSettings on load and on every change; the gate in main.dart reads
// [locked]; the settings rows ask [hashPin] and [verify]. Nothing else touches
// it.
//
// A four-digit PIN is ten thousand guesses, so the salt is what keeps one
// phone's stored hash from answering for another, and the delay is what keeps
// a glance at a notification from raising the lock on the way back.
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

class AppLock {
  AppLock._();

  /// Four digits: the pad, the dots and the sheet are all built for this.
  static const int pinLength = 4;

  /// True while the app should be showing the lock instead of the app. The
  /// gate listens to it; the settings rows never write it.
  static final ValueNotifier<bool> locked = ValueNotifier<bool>(false);

  /// The lock is on when the setting says so and a hash is stored. A hash that
  /// went missing disables the lock rather than locking him out of his own
  /// data: the failure mode has to be an open app, never a locked one.
  static bool enabled = false;
  static int delayMinutes = 5;
  static String pinHash = '';

  /// When the app last left the foreground, so the delay is measured from the
  /// moment he left rather than from the last frame drawn.
  static DateTime? _leftAt;

  static void configure({
    required bool enabled,
    required int delayMinutes,
    required String pinHash,
  }) {
    AppLock.pinHash = pinHash;
    AppLock.delayMinutes = delayMinutes < 0 ? 0 : delayMinutes;
    AppLock.enabled = enabled && pinHash.isNotEmpty;
    if (!AppLock.enabled) locked.value = false;
  }

  /// `sha256:<salt>:<digest>`. A fresh salt per PIN, so the same PIN on two
  /// phones does not store the same string.
  static String hashPin(String pin) {
    final salt = _newSalt();
    return 'sha256:$salt:${_digest(salt, pin)}';
  }

  static bool verify(String pin) {
    final parts = pinHash.split(':');
    if (parts.length != 3 || parts[0] != 'sha256') return false;
    return _digest(parts[1], pin) == parts[2];
  }

  /// Raises the lock now, whatever the delay says. Used when the PIN is turned
  /// on, so the next thing he sees is the pad he just chose.
  static void lockNow() {
    if (enabled) locked.value = true;
  }

  static void unlock() {
    locked.value = false;
    _leftAt = null;
  }

  /// Called when the app leaves the foreground.
  static void onPaused() {
    if (enabled && !locked.value) _leftAt = DateTime.now();
  }

  /// Called when it comes back: locks only when he was away for the delay.
  static void onResumed() {
    if (!enabled || locked.value) return;
    final left = _leftAt;
    _leftAt = null;
    if (left == null) return;
    if (DateTime.now().difference(left).inMinutes >= delayMinutes) {
      locked.value = true;
    }
  }

  static String _digest(String salt, String pin) =>
      sha256.convert(utf8.encode('$salt:$pin')).toString();

  static String _newSalt() {
    final random = Random.secure();
    return base64Url.encode(List<int>.generate(12, (_) => random.nextInt(256)));
  }

  /// Puts the static state back for a test, so one test's PIN cannot answer
  /// for the next.
  @visibleForTesting
  static void reset() {
    locked.value = false;
    enabled = false;
    delayMinutes = 5;
    pinHash = '';
    _leftAt = null;
  }
}
