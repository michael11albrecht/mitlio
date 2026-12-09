// Justification: all fields are final; no meta dependency for @immutable.
// ignore_for_file: avoid_equals_and_hash_code_on_mutable_classes

/// The days a weekly digest looks back.
const digestWindowDays = 7;

/// One live expense as the digest sees it: when it was added and its amount
/// in the group currency (cents).
final class DigestEntry {
  /// Creates an entry. Throws [ArgumentError] for a negative amount.
  DigestEntry({required this.createdAt, required this.amountCents}) {
    if (amountCents < 0) {
      throw ArgumentError.value(amountCents, 'amountCents', 'negative');
    }
  }

  final DateTime createdAt;
  final int amountCents;
}

/// What happened in a group in the last 7 days.
final class WeeklyDigest {
  const WeeklyDigest({required this.count, required this.totalCents});

  /// Expenses added in the window.
  final int count;

  /// Their sum in cents.
  final int totalCents;

  /// No empty digests: only a week with at least one expense is sent.
  bool get shouldSend => count > 0;

  @override
  bool operator ==(Object other) =>
      other is WeeklyDigest &&
      other.count == count &&
      other.totalCents == totalCents;

  @override
  int get hashCode => Object.hash(count, totalCents);

  @override
  String toString() => 'WeeklyDigest($count, $totalCents)';
}

/// Counts and sums the [entries] added in the 7 days before [now]:
/// `now - 7 days < createdAt <= now` (start exclusive, end inclusive).
WeeklyDigest summarizeWeek({
  required Iterable<DigestEntry> entries,
  required DateTime now,
}) {
  final start = now.subtract(const Duration(days: digestWindowDays));
  var count = 0;
  var total = 0;
  for (final e in entries) {
    if (e.createdAt.isAfter(start) && !e.createdAt.isAfter(now)) {
      count++;
      total += e.amountCents;
    }
  }
  return WeeklyDigest(count: count, totalCents: total);
}
