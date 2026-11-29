/// Owing less than this (in cents) never triggers a reminder.
const minReminderCents = 100;

/// Reminders in a row without new activity; then the server stops.
const maxRemindersInARow = 3;

/// The reminder intervals the app offers (days).
const reminderDayChoices = [7, 14, 30];

/// Why a payment reminder is sent or not (`docs/domain-rules.md`, "Payment
/// reminders").
enum ReminderDecision {
  /// Send the reminder.
  send,

  /// The balance is not negative: nothing is owed.
  notOwing,

  /// Owes less than [minReminderCents].
  belowMinimum,

  /// The last change involving the user is less than N days old.
  tooRecent,

  /// [maxRemindersInARow] reminders went out since the last activity.
  limitReached,

  /// The last reminder is less than N days old.
  cooldown,
}

/// Whether to send "you still owe X" to one person in one group.
///
/// [balanceCents] is the net balance (negative = owes, `computeBalances`).
/// [lastActivity] is the newest change involving the user, [lastRemindedAt]
/// the last reminder (null = never) and [remindersSent] how many went out in a
/// row. Time is compared exactly: N days are N x 24 hours.
///
/// Throws [ArgumentError] if [afterDays] is below 1 or [remindersSent]
/// negative.
ReminderDecision decidePaymentReminder({
  required int balanceCents,
  required DateTime lastActivity,
  required DateTime now,
  required int afterDays,
  DateTime? lastRemindedAt,
  int remindersSent = 0,
}) {
  if (afterDays < 1) {
    throw ArgumentError.value(afterDays, 'afterDays', 'must be at least 1');
  }
  if (remindersSent < 0) {
    throw ArgumentError.value(remindersSent, 'remindersSent', 'negative');
  }
  if (balanceCents >= 0) return ReminderDecision.notOwing;
  if (balanceCents > -minReminderCents) return ReminderDecision.belowMinimum;
  final interval = Duration(days: afterDays);
  if (now.difference(lastActivity) < interval) {
    return ReminderDecision.tooRecent;
  }
  if (lastRemindedAt != null) {
    final sinceActivity = !lastRemindedAt.isBefore(lastActivity);
    if (sinceActivity && remindersSent >= maxRemindersInARow) {
      return ReminderDecision.limitReached;
    }
    if (now.difference(lastRemindedAt) < interval) {
      return ReminderDecision.cooldown;
    }
  }
  return ReminderDecision.send;
}
