// note: The settings fields the merge round adds, and the two it retires.
// navTabs and homeSections were stored and carried in every backup while
// nothing read them; the lock's three fields are per install and must never
// travel in a payload.
import 'package:flutter_test/flutter_test.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/services/reminder_switches.dart';

void main() {
  test('the new settings round trip through JSON', () {
    final s = AppSettings(
      remindersCards: false,
      reminderLeadDays: 7,
      textScale: 1.2,
      defaultPeriod: 'thisMonth',
    );
    final back = AppSettings.fromJson(s.toJson());
    expect(back.remindersCards, isFalse);
    expect(back.remindersLoans, isTrue);
    expect(back.remindersCertificates, isTrue);
    expect(back.remindersRecurring, isTrue);
    expect(back.remindersLended, isTrue);
    expect(back.reminderLeadDays, 7);
    expect(back.textScale, closeTo(1.2, 1e-9));
    expect(back.defaultPeriod, 'thisMonth');
  });

  test('an older payload with the two dead keys still restores', () {
    final payload = AppSettings().toJson()
      ..['navTabs'] = ['home', 'gam3ya', 'debts', 'more']
      ..['homeSections'] = ['cashFlow', 'recentTx'];
    final back = AppSettings.fromJson(payload);
    expect(back.defaultPeriod, 'last');
    expect(back.remindersCards, isTrue);
  });

  test('the lock never travels in a payload', () {
    final s = AppSettings(
      appLockEnabled: true,
      appLockDelayMinutes: 15,
      appLockPinHash: 'pbkdf2:abc',
    );
    final json = s.toJson();
    expect(json.containsKey('appLockEnabled'), isFalse);
    expect(json.containsKey('appLockDelayMinutes'), isFalse);
    expect(json.containsKey('appLockPinHash'), isFalse);

    // A payload that carries them anyway is ignored, so a restore comes back
    // open rather than locked with no hash to check.
    final hostile = json
      ..['appLockEnabled'] = true
      ..['appLockPinHash'] = 'pbkdf2:abc';
    final back = AppSettings.fromJson(hostile);
    expect(back.appLockEnabled, isFalse);
    expect(back.appLockPinHash, '');
  });

  test('the family switches default to on and follow the settings', () {
    ReminderSwitches.reset();
    expect(ReminderSwitches.cards, isTrue);
    expect(ReminderSwitches.loans, isTrue);
    expect(ReminderSwitches.certificates, isTrue);
    expect(ReminderSwitches.recurring, isTrue);
    expect(ReminderSwitches.lended, isTrue);

    ReminderSwitches.apply(
      cards: false,
      loans: true,
      certificates: false,
      recurring: true,
      lended: false,
    );
    expect(ReminderSwitches.cards, isFalse);
    expect(ReminderSwitches.loans, isTrue);
    expect(ReminderSwitches.certificates, isFalse);
    expect(ReminderSwitches.recurring, isTrue);
    expect(ReminderSwitches.lended, isFalse);
    ReminderSwitches.reset();
  });

  test('the text scale is clamped on the way in', () {
    final back = AppSettings.fromJson({'textScale': 4.0});
    expect(back.textScale, closeTo(1.3, 1e-9));
    final small = AppSettings.fromJson({'textScale': 0.1});
    expect(small.textScale, closeTo(0.9, 1e-9));
  });
}
