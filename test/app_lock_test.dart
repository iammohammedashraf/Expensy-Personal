// The lock's rules, without a screen: a PIN is stored hashed with its own
// salt, a PIN that does not match does not open it, and a lock whose hash went
// missing opens rather than traps him.
import 'package:flutter_test/flutter_test.dart';

import 'package:expensy/services/app_lock.dart';

void main() {
  setUp(AppLock.reset);
  tearDown(AppLock.reset);

  test('a PIN verifies against its own hash and nothing else', () {
    final hash = AppLock.hashPin('1234');
    AppLock.configure(enabled: true, delayMinutes: 5, pinHash: hash);

    expect(hash.startsWith('sha256:'), isTrue);
    expect(AppLock.verify('1234'), isTrue);
    expect(AppLock.verify('1235'), isFalse);
    expect(AppLock.verify(''), isFalse);
    expect(AppLock.verify('12345'), isFalse);
  });

  test('the same PIN on two installs does not store the same string', () {
    final a = AppLock.hashPin('1234');
    final b = AppLock.hashPin('1234');
    expect(a, isNot(b), reason: 'the salt is what makes a stolen file useless');
    // Both still answer for the PIN they were made from.
    AppLock.configure(enabled: true, delayMinutes: 5, pinHash: a);
    expect(AppLock.verify('1234'), isTrue);
    AppLock.configure(enabled: true, delayMinutes: 5, pinHash: b);
    expect(AppLock.verify('1234'), isTrue);
  });

  test('a lock with no hash is not a lock', () {
    AppLock.configure(enabled: true, delayMinutes: 0, pinHash: '');
    expect(AppLock.enabled, isFalse);
    expect(AppLock.locked.value, isFalse);
    AppLock.onPaused();
    AppLock.onResumed();
    expect(AppLock.locked.value, isFalse,
        reason: 'a missing hash must open the app, never trap him in it');
  });

  test('a hash that is not one of ours is refused', () {
    AppLock.configure(enabled: true, delayMinutes: 5, pinHash: 'pbkdf2:abc');
    expect(AppLock.verify('1234'), isFalse);
  });

  test('coming back after the delay raises the lock', () {
    AppLock.configure(
        enabled: true, delayMinutes: 0, pinHash: AppLock.hashPin('1234'));
    AppLock.onPaused();
    AppLock.onResumed();
    expect(AppLock.locked.value, isTrue);

    AppLock.unlock();
    expect(AppLock.locked.value, isFalse);
  });

  test('a glance at a notification does not raise it', () {
    AppLock.configure(
        enabled: true, delayMinutes: 5, pinHash: AppLock.hashPin('1234'));
    AppLock.onPaused();
    AppLock.onResumed();
    expect(AppLock.locked.value, isFalse,
        reason: 'the delay is measured from when he left, not from a frame');
  });

  test('turning the lock off drops it at once', () {
    AppLock.configure(
        enabled: true, delayMinutes: 0, pinHash: AppLock.hashPin('1234'));
    AppLock.onPaused();
    AppLock.onResumed();
    expect(AppLock.locked.value, isTrue);

    AppLock.configure(enabled: false, delayMinutes: 0, pinHash: '');
    expect(AppLock.locked.value, isFalse);
    expect(AppLock.enabled, isFalse);
  });
}
