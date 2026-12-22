// note: The five reminder-family switches in one place. AppProvider applies
// AppSettings to this on load and on every change; the five schedulers read it
// at scheduling time. Nothing here holds state of its own beyond the flags:
// the settings object stays the source of truth.

/// Which reminder families may schedule a notification.
///
/// A family that is off schedules nothing. Every service's rescheduleAll
/// cancels before it re-adds, so turning a family off and re-running the
/// reschedule is what clears what was already queued for it.
class ReminderSwitches {
  ReminderSwitches._();

  static bool cards = true;
  static bool loans = true;
  static bool certificates = true;
  static bool recurring = true;
  static bool lended = true;

  static void apply({
    required bool cards,
    required bool loans,
    required bool certificates,
    required bool recurring,
    required bool lended,
  }) {
    ReminderSwitches.cards = cards;
    ReminderSwitches.loans = loans;
    ReminderSwitches.certificates = certificates;
    ReminderSwitches.recurring = recurring;
    ReminderSwitches.lended = lended;
  }

  /// Back to every family on, which is the shipped default.
  static void reset() => apply(
        cards: true,
        loans: true,
        certificates: true,
        recurring: true,
        lended: true,
      );
}
