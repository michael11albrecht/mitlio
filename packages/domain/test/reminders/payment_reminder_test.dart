import 'package:glados/glados.dart';
import 'package:mitlio_domain/mitlio_domain.dart';

import '../support/domain_rules_examples.dart';
import '../support/no_shrink.dart';

final _t0 = DateTime.utc(2026);

ReminderDecision _decide({
  required int balance,
  required DateTime now,
  DateTime? lastActivity,
  DateTime? lastRemindedAt,
  int remindersSent = 0,
  int afterDays = 14,
}) => decidePaymentReminder(
  balanceCents: balance,
  lastActivity: lastActivity ?? _t0,
  lastRemindedAt: lastRemindedAt,
  remindersSent: remindersSent,
  now: now,
  afterDays: afterDays,
);

extension on Any {
  Generator<int> get balance => intNoShrink(-500000, 500000);
  Generator<int> get days => choose([7, 14, 30]);
  Generator<int> get hours => intNoShrink(0, 24 * 120);
}

void main() {
  group('examples from docs/domain-rules.md', () {
    for (final row in domainRulesRows('payment_reminder')) {
      test(row['name'] as String, () {
        final reminded = row['lastRemindedAt'] as String?;
        expect(
          decidePaymentReminder(
            balanceCents: row['balance'] as int,
            lastActivity: DateTime.parse(row['lastActivity'] as String),
            lastRemindedAt: reminded == null ? null : DateTime.parse(reminded),
            remindersSent: (row['remindersSent'] as int?) ?? 0,
            now: DateTime.parse(row['now'] as String),
            afterDays: row['afterDays'] as int,
          ).name,
          row['decision'],
        );
      });
    }
  });

  group('edge cases', () {
    test('afterDays below 1 throws, naming the argument', () {
      for (final days in [0, -7]) {
        expect(
          () => _decide(balance: -500, now: _t0, afterDays: days),
          throwsA(
            isA<ArgumentError>()
                .having((e) => e.name, 'name', 'afterDays')
                .having((e) => e.invalidValue, 'value', days),
          ),
        );
      }
    });

    test('negative remindersSent throws, naming the argument', () {
      expect(
        () => _decide(balance: -500, now: _t0, remindersSent: -1),
        throwsA(
          isA<ArgumentError>()
              .having((e) => e.name, 'name', 'remindersSent')
              .having((e) => e.invalidValue, 'value', -1),
        ),
      );
    });

    test('more than the limit is still the limit', () {
      expect(
        _decide(
          balance: -500,
          now: _t0.add(const Duration(days: 400)),
          lastRemindedAt: _t0.add(const Duration(days: 300)),
          remindersSent: maxRemindersInARow + 2,
        ),
        ReminderDecision.limitReached,
      );
    });

    test('the choices are 7, 14 and 30 days', () {
      expect(reminderDayChoices, [7, 14, 30]);
    });

    test('limit is exactly maxRemindersInARow', () {
      final later = _t0.add(const Duration(days: 400));
      final reminded = _t0.add(const Duration(days: 300));
      expect(
        _decide(
          balance: -500,
          now: later,
          lastRemindedAt: reminded,
          remindersSent: maxRemindersInARow - 1,
        ),
        ReminderDecision.send,
      );
      expect(
        _decide(
          balance: -500,
          now: later,
          lastRemindedAt: reminded,
          remindersSent: maxRemindersInARow,
        ),
        ReminderDecision.limitReached,
      );
    });

    test('activity at the same instant as the reminder keeps the count', () {
      expect(
        _decide(
          balance: -500,
          now: _t0.add(const Duration(days: 100)),
          lastRemindedAt: _t0,
          remindersSent: maxRemindersInARow,
        ),
        ReminderDecision.limitReached,
      );
    });

    test('minimum is 100 cents', () {
      expect(minReminderCents, 100);
      expect(maxRemindersInARow, 3);
    });
  });

  group('properties', () {
    Glados2(any.balance, any.days).test('never send to someone who is owed', (
      balance,
      days,
    ) {
      final d = _decide(
        balance: balance.abs(),
        now: _t0.add(const Duration(days: 1000)),
        afterDays: days,
      );
      expect(d, ReminderDecision.notOwing);
    });

    Glados3(any.balance, any.days, any.hours).test(
      'send needs the debt, the minimum and N full days',
      (balance, days, hours) {
        final now = _t0.add(Duration(hours: hours));
        final d = _decide(balance: balance, now: now, afterDays: days);
        if (d == ReminderDecision.send) {
          expect(balance <= -minReminderCents, isTrue);
          expect(hours >= days * 24, isTrue);
        }
        if (balance <= -minReminderCents && hours >= days * 24) {
          expect(d, ReminderDecision.send);
        }
      },
    );

    Glados3(any.balance, any.days, any.hours).test(
      'a reminder inside the cooldown is never sent',
      (balance, days, hours) {
        final now = _t0.add(const Duration(days: 365));
        final reminded = now.subtract(Duration(hours: hours % (days * 24)));
        final d = _decide(
          balance: balance,
          now: now,
          lastRemindedAt: reminded,
          remindersSent: 1,
          afterDays: days,
        );
        expect(d, isNot(ReminderDecision.send));
      },
    );

    Glados3(any.balance, any.days, any.intNoShrink(0, 10)).test(
      'new activity after the reminder resets the count',
      (balance, days, sent) {
        final reminded = _t0.add(const Duration(days: 10));
        final activity = reminded.add(const Duration(days: 1));
        final now = activity.add(Duration(days: days));
        final d = _decide(
          balance: balance,
          lastActivity: activity,
          lastRemindedAt: reminded,
          remindersSent: sent,
          now: now,
          afterDays: days,
        );
        expect(d, isNot(ReminderDecision.limitReached));
      },
    );

    Glados3(any.balance, any.days, any.hours).test(
      'a later now never turns send into a worse decision for the same state',
      (balance, days, hours) {
        final a = _t0.add(Duration(hours: hours));
        final b = a.add(const Duration(hours: 5));
        final da = _decide(balance: balance, now: a, afterDays: days);
        final db = _decide(balance: balance, now: b, afterDays: days);
        if (da == ReminderDecision.send) {
          expect(db, ReminderDecision.send);
        }
      },
    );
  });
}
