# Equivalent mutants (packages/domain)

Surviving mutants that no behavioural test can distinguish from the original.
Source: `make mutate` (mutation_test 1.8.1). Review this list when the tool
or the domain code changes; a new survivor must be killed or added here with a reason.

The nightly workflow (`mutation-nightly.yml`) parses this file to skip recorded equivalents: the
`hashCode` `Files:` list, `` `path:line` `` entries and the `% -N` bullets. Keep those formats, or the
run fails loudly. Other entries (e.g. regex alternatives) are still filed as issues.

## `hashCode` argument order (34 mutants)

Mutation: reorder the arguments of `Object.hash(...)` in a `hashCode` getter
(`Object.hash(a, b)` becomes `Object.hash(b, a)`).

Why equivalent: the contract of `hashCode` is "equal objects have equal hashes".
Both orders satisfy it, and the concrete hash value is an unspecified
implementation detail (it can differ per VM run). Only a test that pins a
literal hash value could tell them apart, which would assert the implementation
rather than behaviour. Equality and hash consistency are already tested.

Files: `core/result.dart` (2), `expense/expense_error.dart` (5),
`expense/settlement_error.dart` (1), `members/member.dart` (1),
`money/money.dart` (1), `payment/epc_qr.dart` (2), `rides/ride_period.dart` (4), `rides/vehicle_cost.dart` (4),
`settle/simplify_debts.dart` (2), `split/split_error.dart` (5),
`sync/hlc_error.dart` (3), `sync/hlc.dart` (2), `trip/trip_error.dart` (2).

Verified per file: `expense_error.dart` (5, #118), `split_error.dart` (5, #119)
and `ride_period.dart` (4, #120) have no other survivors. The nightly run re-filed
the same hash mutants as #256, #257 (`vehicle_cost.dart`, plus one real survivor, the `MoneyOverflow`
value, now killed), #258 and #277 (`split_error.dart`, same 5 as #119); they are equivalent as described above. #276 re-filed the five
`expense_error.dart` hash mutants (lines 38, 70, 88, 107 x2); same reason, no other survivors.

## Modulo by a negated constant (3 mutants)

- `payment/epc_qr.dart` `amount.cents % 100` becomes `% -100`.
- `payment/iban.dart` `... % 97` becomes `% -97` (two places).

Why equivalent: Dart's `%` is the Euclidean modulo, whose result depends only on
the absolute value of the divisor (`a % -n == a % n`).

## Sum sign in `simplifyDebts` (1 mutant)

`settle/simplify_debts.dart:50`: `s + BigInt.from(v)` becomes `s - BigInt.from(v)`.

Why equivalent: the sum is only compared to zero, and `-x == 0` iff `x == 0`.
The sum is not used afterwards.

## Counter overflow guard `>=` vs `==` (1 mutant)

`sync/hlc.dart:113`: `counter >= maxCounter` becomes `counter == maxCounter`.

Why equivalent: `counter` is always the counter of an existing `Hlc`, or the max
of two, and the `Hlc` constructor rejects values above `maxCounter`. So
`counter > maxCounter` is unreachable.

## Regex alternatives subsumed by an earlier alternative (2 mutants)

`receipt/parse_receipt.dart` (#303):

- `_strongKw` `grand total` becomes `!(grand total)`.
- `_cardKw` `ec-karte` becomes `!(ec-karte)`.

Why equivalent: both patterns are only used with `hasMatch`, and a shorter
alternative already matches every input the removed one did (`total`, and `ec`
followed by a word boundary before `-`). Removing the longer alternative cannot
change whether a row matches.

## Receipt confidence gate `>=` vs `>` (1 mutant)

`receipt/parse_receipt.dart:186`: `confidence >= receiptMinConfidence` becomes `>`.

Why equivalent: `receiptMinConfidence` is 50 and no code path can produce exactly
50. Strong totals are 85 with adjustments of -25 (distinct strong amounts), +10
(weak match), +5 (items sum to total) and -25 (a line item above the total; it
cannot combine with +5). That gives 35, 45, 60, 65, 70, 75, 85, 90, 95, 100 and
never 50. Weak totals are 60 or 70, or 35/45 after the -25. The other 12
survivors of #303 are killed by tests in `parse_receipt_test.dart`.
