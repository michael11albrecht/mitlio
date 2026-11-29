import 'package:glados/glados.dart';
import 'package:mitlio_domain/mitlio_domain.dart';

import '../support/domain_rules_examples.dart';
import '../support/no_shrink.dart';

final _now = DateTime.utc(2026, 1, 11, 17);

DigestEntry _e(int hoursAgo, int cents) => DigestEntry(
  createdAt: _now.subtract(Duration(hours: hoursAgo)),
  amountCents: cents,
);

extension on Any {
  Generator<List<DigestEntry>> get entries => list(
    combine2(
      intNoShrink(-24, 400),
      intNoShrink(0, 100000),
      _e,
    ),
  );
}

void main() {
  group('examples from docs/domain-rules.md', () {
    for (final row in domainRulesRows('weekly_digest')) {
      test(row['name'] as String, () {
        final d = summarizeWeek(
          now: DateTime.parse(row['now'] as String),
          entries: [
            for (final e
                in (row['entries'] as List).cast<Map<String, dynamic>>())
              DigestEntry(
                createdAt: DateTime.parse(e['at'] as String),
                amountCents: e['cents'] as int,
              ),
          ],
        );
        expect(d.count, row['count']);
        expect(d.totalCents, row['total']);
        expect(d.shouldSend, row['send']);
      });
    }
  });

  group('edge cases', () {
    test('a negative amount throws, naming the argument', () {
      expect(
        () => _e(1, -1),
        throwsA(
          isA<ArgumentError>()
              .having((e) => e.name, 'name', 'amountCents')
              .having((e) => e.invalidValue, 'value', -1),
        ),
      );
    });

    test('the window is 7 days', () {
      expect(digestWindowDays, 7);
    });

    test('value semantics', () {
      const a = WeeklyDigest(count: 1, totalCents: 2);
      expect(a, const WeeklyDigest(count: 1, totalCents: 2));
      expect(a.hashCode, const WeeklyDigest(count: 1, totalCents: 2).hashCode);
      expect(a == const WeeklyDigest(count: 2, totalCents: 2), isFalse);
      expect(a == const WeeklyDigest(count: 1, totalCents: 3), isFalse);
      expect(a.toString(), 'WeeklyDigest(1, 2)');
    });

    test('shouldSend only with at least one expense', () {
      expect(const WeeklyDigest(count: 0, totalCents: 0).shouldSend, isFalse);
      expect(const WeeklyDigest(count: 1, totalCents: 0).shouldSend, isTrue);
    });

    test('a zero-amount expense still counts', () {
      final d = summarizeWeek(entries: [_e(1, 0)], now: _now);
      expect(d.count, 1);
      expect(d.totalCents, 0);
    });
  });

  group('properties', () {
    Glados(any.entries).test('count and total only cover the window', (es) {
      final d = summarizeWeek(entries: es, now: _now);
      final inWindow = es.where((e) {
        final h = _now.difference(e.createdAt).inHours;
        return h >= 0 && h < 7 * 24;
      }).toList();
      expect(d.count, inWindow.length);
      expect(d.totalCents, inWindow.fold<int>(0, (a, e) => a + e.amountCents));
      expect(d.shouldSend, inWindow.isNotEmpty);
    });

    Glados(any.entries).test('order does not matter', (es) {
      expect(
        summarizeWeek(entries: es.reversed, now: _now),
        summarizeWeek(entries: es, now: _now),
      );
    });

    Glados2(any.entries, any.entries).test('splitting the list adds up', (
      a,
      b,
    ) {
      final all = summarizeWeek(entries: [...a, ...b], now: _now);
      final da = summarizeWeek(entries: a, now: _now);
      final db = summarizeWeek(entries: b, now: _now);
      expect(all.count, da.count + db.count);
      expect(all.totalCents, da.totalCents + db.totalCents);
    });
  });
}
