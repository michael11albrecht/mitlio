# Domain rules

Normative spec for `packages/domain` (`mitlio_domain`). Agents implement exactly this; if something here is
ambiguous, comment on the issue instead of guessing. Plan context: `IMPLEMENTATION_PLAN.md` §2.5, P2.

The fenced `json` blocks marked `<!-- examples:NAME -->` are golden test data. Table-driven tests load this file
(`packages/domain/test/support/domain_rules_examples.dart`), so the doc and the tests can never disagree.

## Conventions

- **Money is `int` in minor units** ("cents"). Never `double`, never `num` arithmetic on amounts.
- **No `DateTime.now()`, `Random()`, UUIDs** in domain code. Callers pass ids and dates in.
- **Web safety:** the domain is compiled with dart2js for the web calculator. Ints are only exact up to 2^53.
  Any intermediate product that can exceed that (`a × b` of amounts/rates/distances) uses `BigInt`.
  `Money.maxAbsCents = 999999999999999` (just under 10^15); results beyond that throw `MoneyOverflow`.
- **Validation returns, programmer errors throw.** User-reachable invalid input → `Result.err(<sealed error>)`.
  Violated preconditions that callers must guarantee (negative weights passed internally, mismatched
  currencies in `Money` arithmetic) → `ArgumentError`.
- **Error class names are unique across the package** (one barrel export). When a variant name is already taken by
  another error family, prefix it with the family name, e.g. `SettlementUnknownMember`, `TripNoParticipants`.
- **Layout:** one concept per file under `lib/src/<area>/`, exported from `lib/mitlio_domain.dart`
  (keep the export list sorted). Tests mirror it under `test/<area>/`.
- **Every public function:** example tests (from this doc), ≥ 1 `glados` property test, edge cases.

## Shared types (P2-T01)

```dart
sealed class Result<T, E> { … }        // Ok<T, E>(value) / Err<T, E>(error); exhaustive switch
final class Ok<T, E> extends Result<T, E> { final T value; }
final class Err<T, E> extends Result<T, E> { final E error; }

final class Currency {                 // value equality on code
  final String code;                   // ISO 4217, upper-case
  final int minorUnits;                // EUR 2, JPY 0, KWD 3
  static Currency? tryParse(String code);
  static const eur, usd, gbp, chf, jpy, …;  // at least: EUR USD GBP CHF JPY SEK NOK DKK PLN CZK HUF
}                                            // RON BGN TRY ISK(0) KWD(3) CAD AUD NZD

final class Money implements Comparable<Money> {   // value equality on (cents, currency)
  final int cents; final Currency currency;
  Money(int cents, Currency currency);             // throws MoneyOverflow if |cents| > maxAbsCents
  Money operator +(Money o); Money operator -(Money o); Money operator -();
  bool get isZero, isNegative, isPositive;
  // different currencies in + - compareTo → ArgumentError
}

final class Member {                   // the minimal member view the domain needs
  final String id; final int position;
}
List<Member> tieOrder(Iterable<Member> members);  // sorted by position, then id (String.compareTo)
```

`Money` has no formatting (locale formatting is the app's job). There is a `toString()` for debugging only.

## Allocation — largest remainder (P2-T02)

```dart
List<int> allocate(int total, List<int> weights);
```

- `total >= 0`; every weight `>= 0`; `sum(weights) > 0` — otherwise `ArgumentError`.
- Weight 0 always receives 0.
- Index order **is** the tie order. Callers order participants with `tieOrder` first.
- Algorithm: `W = Σ weights`. For each i: `q_i = floor(total × w_i / W)`, `r_i = (total × w_i) mod W`
  (BigInt). `left = total − Σ q_i`. Give +1 to the `left` indices with the largest `r_i`; on equal `r_i`,
  the lower index wins.
- Guarantees: `Σ result = total`; same input → same output; equal weights differ by at most 1.

<!-- examples:allocate -->
```json
[
  {"total": 100,  "weights": [1, 1, 1],    "result": [34, 33, 33]},
  {"total": 1000, "weights": [1, 2],       "result": [333, 667]},
  {"total": 10,   "weights": [1, 1, 1, 0], "result": [4, 3, 3, 0]},
  {"total": 5,    "weights": [3, 3, 1],    "result": [2, 2, 1]},
  {"total": 1,    "weights": [1, 1, 1],    "result": [1, 0, 0]},
  {"total": 0,    "weights": [1, 1],       "result": [0, 0]}
]
```

`[3, 3, 1]` with 5: floors `[2, 2, 0]`, remainders `[1, 1, 5]` → the one left-over cent goes to index 2.

## Split modes (P2-T03)

```dart
sealed class SplitSpec {}
final class EqualSplit extends SplitSpec   { final Set<String> participants; }
final class SharesSplit extends SplitSpec  { final Map<String, int> weights; }      // 0 = excluded
final class PercentSplit extends SplitSpec { final Map<String, int> basisPoints; }  // must sum to 10000
final class ExactSplit extends SplitSpec   { final Map<String, int> cents; }        // must sum to amount

Result<Map<String, int>, SplitError> computeShares({
  required int amountCents, required SplitSpec spec, required List<Member> members,
});

sealed class SplitError {}
// AmountNotPositive, NoParticipants, UnknownMember(id), NegativeValue(id),
// PercentNotFull(sum), ExactMismatch(sum, expected)
```

- The result maps **every** member in `members` to a share (0 for not participating), so callers can rely on
  the key set.
- Members not mentioned in the spec's map/set participate with 0.
- `EqualSplit` = `allocate` with weight 1 per participant. `SharesSplit` = `allocate` with the weights.
  `PercentSplit` = `allocate` with the basis points as weights after checking `Σ == 10000`.
  `ExactSplit` = taken as-is after checking `Σ == amount`, each `>= 0`.
- Always use `tieOrder(members)` for the weight order.
- Check order (the first failure wins): amount > 0 → unknown ids → negative values → mode sum checks → at
  least one participant with share/weight > 0.

Members for the examples: `A(pos 0)`, `B(pos 1)`, `C(pos 2)`.

<!-- examples:split -->
```json
[
  {"amount": 1000, "spec": {"equal": ["A", "B", "C"]},                   "shares": {"A": 334, "B": 333, "C": 333}},
  {"amount": 1000, "spec": {"equal": ["A", "C"]},                        "shares": {"A": 500, "B": 0, "C": 500}},
  {"amount": 1000, "spec": {"shares": {"A": 2, "B": 1, "C": 1}},         "shares": {"A": 500, "B": 250, "C": 250}},
  {"amount": 1000, "spec": {"shares": {"A": 1, "B": 0, "C": 1}},         "shares": {"A": 500, "B": 0, "C": 500}},
  {"amount": 1000, "spec": {"percent": {"A": 5000, "B": 2500, "C": 2500}}, "shares": {"A": 500, "B": 250, "C": 250}},
  {"amount": 1001, "spec": {"percent": {"A": 3333, "B": 3333, "C": 3334}}, "shares": {"A": 334, "B": 333, "C": 334}},
  {"amount": 1000, "spec": {"exact": {"A": 600, "B": 400}},              "shares": {"A": 600, "B": 400, "C": 0}},
  {"amount": 1000, "spec": {"exact": {"A": 600, "B": 300}},              "error": "ExactMismatch"},
  {"amount": 1000, "spec": {"percent": {"A": 5000, "B": 4000}},          "error": "PercentNotFull"},
  {"amount": 1000, "spec": {"equal": []},                                "error": "NoParticipants"},
  {"amount": 1000, "spec": {"equal": ["A", "X"]},                        "error": "UnknownMember"},
  {"amount": 0,    "spec": {"equal": ["A", "B"]},                        "error": "AmountNotPositive"}
]
```

Percent 1001 walk-through: floors `[333, 333, 333]`, remainders `[6333, 6333, 7334]`, two cents left → C
(7334), then A (6333, wins the tie against B by order).

**Tie order example:** members `X(pos 1, id "b")`, `Y(pos 0, id "z")`, `Z(pos 0, id "a")` → order `Z, Y, X`;
equal split of 100 → `Z 34, Y 33, X 33`.

## Expense and settlement (P2-T04)

```dart
final class Expense {
  final String id; final String title; final int amountCents; final Currency currency; final DateTime date;
  final Map<String, int> payers;   // memberId → paid cents, every value > 0, Σ == amountCents
  final Map<String, int> shares;   // memberId → share cents (computed), Σ == amountCents
  static Result<Expense, ExpenseError> create({
    required String id, required String title, required int amountCents, required Currency currency,
    required DateTime date, required Map<String, int> payers, required SplitSpec split,
    required List<Member> members,
  });
}
// ExpenseError: EmptyTitle, InvalidSplit(SplitError), NoPayer, PayerNotMember(id),
//               NonPositivePayment(id), PayersMismatch(sum, expected)

final class Settlement {
  final String id; final String fromId; final String toId; final int amountCents; final Currency currency;
  final DateTime date;
  static Result<Settlement, SettlementError> create({…, required List<Member> members});
}
// SettlementError: SettlementNonPositiveAmount, SelfTransfer, SettlementUnknownMember(id)
```

- The constructor is private: an invalid `Expense`/`Settlement` cannot exist.
- `title` is trimmed; empty after trimming → `EmptyTitle`.
- Expense check order: title → amount and split (via `computeShares`) → payers.

## Balances (P2-T05)

```dart
Map<String, int> computeBalances({
  required List<Member> members, required Iterable<Expense> expenses, required Iterable<Settlement> settlements,
});
```

`net(m) = Σ paid(m) − Σ share(m) + Σ sent(m) − Σ received(m)`. Positive = gets money back. Every member is a
key (0 if untouched). Ids not in `members`, or more than one currency → `ArgumentError`. Guarantee: `Σ net == 0`.

<!-- examples:balances -->
```json
[
  {
    "members": ["A", "B", "C"],
    "expenses": [
      {"payers": {"A": 3000}, "shares": {"A": 1000, "B": 1000, "C": 1000}},
      {"payers": {"B": 600},  "shares": {"A": 300, "B": 300}}
    ],
    "settlements": [],
    "balances": {"A": 1700, "B": -700, "C": -1000}
  },
  {
    "members": ["A", "B", "C"],
    "expenses": [
      {"payers": {"A": 3000}, "shares": {"A": 1000, "B": 1000, "C": 1000}},
      {"payers": {"B": 600},  "shares": {"A": 300, "B": 300}}
    ],
    "settlements": [{"from": "C", "to": "A", "amount": 1000}],
    "balances": {"A": 700, "B": -700, "C": 0}
  }
]
```

## Simplify debts (P2-T06)

```dart
final class Transfer { final String fromId; final String toId; final int amountCents; }
List<Transfer> simplifyDebts(Map<String, int> balances, List<Member> members);
```

- `Σ balances != 0`, or a key not in `members` → `ArgumentError`.
- Greedy loop: pick the debtor with the most negative balance and the creditor with the most positive
  balance. Ties go to the earlier member in `tieOrder(members)`. Transfer `min(|debt|, credit)`, update both,
  and repeat until all are 0.
- Guarantees: ≤ n−1 transfers; applying them zeroes every balance; no self-transfers; no zero transfers;
  deterministic.

<!-- examples:simplify -->
```json
[
  {"balances": {"A": 1700, "B": -700, "C": -1000},
   "transfers": [{"from": "C", "to": "A", "amount": 1000}, {"from": "B", "to": "A", "amount": 700}]},
  {"balances": {"A": 500, "B": 500, "C": -600, "D": -400},
   "transfers": [{"from": "C", "to": "A", "amount": 500}, {"from": "D", "to": "B", "amount": 400},
                 {"from": "C", "to": "B", "amount": 100}]},
  {"balances": {"A": 0, "B": 0}, "transfers": []}
]
```

## Trip cost (P2-T07)

Units avoid floating point:

| Input | Unit | Example |
|---|---|---|
| `distanceMeters` | int metres (one way) | 250 km → `250000` |
| `consumptionMilliPer100km` | thousandths of a litre (or kWh) per 100 km | 6.5 l → `6500` |
| `pricePerUnitMilli` | thousandths of the major currency unit per litre/kWh | 1.799 €/l → `1799` |
| `wearMilliPerKm` | thousandths of the major unit per km | 0.05 €/km → `50` |
| `kmRateMilliPerKm` | thousandths of the major unit per km (replaces fuel + wear) | 0.30 €/km → `300` |
| `tollsCents`, `ferryCents` | minor units, totals for the whole trip (not doubled) | |

```dart
final class TripInput {
  final int distanceMeters; final bool roundTrip; final Currency currency;
  final TripCostMode mode;             // sealed: Consumption(consumptionMilliPer100km, pricePerUnitMilli,
                                       //                     wearMilliPerKm = 0) | KmRate(kmRateMilliPerKm)
  final int tollsCents, ferryCents;    // default 0
  final String driverId; final Set<String> passengerIds; final bool driverCounts;
}
final class TripCost { final int fuelCents, wearCents, kmRateCents, tollsCents, ferryCents, totalCents;
                       final Map<String, int> shares; }
Result<TripCost, TripError> computeTripCost(TripInput input, List<Member> members);
Result<Expense, ExpenseError> tripToExpense(…);   // payer = driver (pays totalCents), split = the shares above
// TripError: NonPositiveDistance, TripNegativeValue(field), TripNoParticipants, DriverIsPassenger, TripUnknownMember(id),
//            UnsupportedCurrency (minorUnits > 3)
```

- `d = distanceMeters × (roundTrip ? 2 : 1)`. Let `k = 10^(3 − minorUnits)` (EUR: 10).
- `fuel = roundHalfUp(d × consumption × price / (10^8 × k))` (EUR: divisor `1e9`).
- `wear = roundHalfUp(d × wear / (1000 × k))`; `kmRate = roundHalfUp(d × rate / (1000 × k))`.
- `total = fuel + wear + kmRate + tolls + ferry` (each component is rounded separately).
- Participants = passengers + driver if `driverCounts`. Shares = equal `allocate` over the participants in
  `tieOrder`.
- All intermediate products use `BigInt`.

<!-- examples:trip -->
```json
[
  {"name": "consumption, driver counts",
   "input": {"distanceMeters": 250000, "roundTrip": false, "consumption": 6500, "price": 1799,
             "driver": "A", "passengers": ["B", "C"], "driverCounts": true},
   "fuel": 2923, "total": 2923, "shares": {"A": 975, "B": 974, "C": 974}},
  {"name": "consumption, driver free",
   "input": {"distanceMeters": 250000, "roundTrip": false, "consumption": 6500, "price": 1799,
             "driver": "A", "passengers": ["B", "C"], "driverCounts": false},
   "fuel": 2923, "total": 2923, "shares": {"A": 0, "B": 1462, "C": 1461}},
  {"name": "round trip rounds once on doubled distance",
   "input": {"distanceMeters": 250000, "roundTrip": true, "consumption": 6500, "price": 1799,
             "driver": "A", "passengers": ["B"], "driverCounts": true},
   "fuel": 5847, "total": 5847, "shares": {"A": 2924, "B": 2923}},
  {"name": "wear and tolls",
   "input": {"distanceMeters": 250000, "roundTrip": false, "consumption": 6500, "price": 1799, "wear": 50,
             "tollsCents": 1150, "driver": "A", "passengers": ["B"], "driverCounts": true},
   "fuel": 2923, "wear": 1250, "total": 5323, "shares": {"A": 2662, "B": 2661}},
  {"name": "km rate",
   "input": {"distanceMeters": 250000, "roundTrip": false, "kmRate": 300,
             "driver": "A", "passengers": ["B", "C"], "driverCounts": false},
   "kmRateCents": 7500, "total": 7500, "shares": {"A": 0, "B": 3750, "C": 3750}}
]
```

Check: 250 km × 6.5 l/100 km = 16.25 l × 1.799 € = 29.23375 € → 2923 ct. Round trip: 58.4675 € → 5847 ct.

## FX conversion (P2-T08)

```dart
final class FxRate { final int ppm; }  // units of `to` major per 1 `from` major × 1e6; ppm > 0 else ArgumentError
Money convert(Money amount, Currency to, FxRate rate);
```

`result = roundHalfEven(cents × ppm × 10^to.minor / (10^6 × 10^from.minor))` using BigInt. The rate is frozen
on the expense by the caller.

<!-- examples:fx -->
```json
[
  {"cents": 10000, "from": "USD", "to": "EUR", "ppm": 920000,  "result": 9200},
  {"cents": 1000,  "from": "JPY", "to": "EUR", "ppm": 6200,    "result": 620},
  {"cents": 15,    "from": "USD", "to": "EUR", "ppm": 1100000, "result": 16},
  {"cents": 25,    "from": "USD", "to": "EUR", "ppm": 1100000, "result": 28},
  {"cents": 5,     "from": "USD", "to": "EUR", "ppm": 1100000, "result": 6},
  {"cents": 1234,  "from": "EUR", "to": "JPY", "ppm": 160000000, "result": 1974}
]
```

The half-even cases: 16.5 → 16, 27.5 → 28, 5.5 → 6. The last example is 12.34 € × 160 = 1974.4 → 1974 ¥.

## PayPal.Me link (P2-T09)

```dart
Result<Uri, PayPalError> buildPayPalMeLink({required String handle, required Money amount});
// PayPalError: InvalidHandle, NonPositiveAmount
```

- Normalise the handle: trim, strip a leading `@`, `https://`, `http://`, `www.` and `paypal.me/`
  (case-insensitive), strip one trailing `/`. The remainder must match `^[A-Za-z0-9]{1,20}$`.
- Amount: `cents > 0`. Format = major units with exactly `minorUnits` decimals and `.` as the separator,
  then the ISO code.
- Result: `https://paypal.me/<handle>/<amount><CODE>`.

<!-- examples:paypal -->
```json
[
  {"handle": "maxmuster",                    "cents": 1234, "currency": "EUR", "url": "https://paypal.me/maxmuster/12.34EUR"},
  {"handle": " @MaxMuster ",                 "cents": 5,    "currency": "EUR", "url": "https://paypal.me/MaxMuster/0.05EUR"},
  {"handle": "https://www.paypal.me/max42/", "cents": 1000, "currency": "JPY", "url": "https://paypal.me/max42/1000JPY"},
  {"handle": "max muster",                   "cents": 1234, "currency": "EUR", "error": "InvalidHandle"},
  {"handle": "",                             "cents": 1234, "currency": "EUR", "error": "InvalidHandle"},
  {"handle": "maxmuster",                    "cents": 0,    "currency": "EUR", "error": "NonPositiveAmount"}
]
```

## PayPal.Me handle and link (PU-T02)

`PaypalMeHandle` (same file as `buildPayPalMeLink`) is the validated form of what a user types into the profile.

```dart
final class PaypalMeHandle {
  final String value;                       // bare handle, case preserved
  static Result<PaypalMeHandle, PayPalError> parse(String input);   // PayPalError: InvalidHandle
  String format();                          // 'paypal.me/<value>'; parse(format()) == the same handle
  Result<Uri, PayPalError> link({Money? amount});   // NonPositiveAmount if amount <= 0
}
```

- `parse` normalises like `buildPayPalMeLink` (which now delegates to it) and additionally cuts everything from
  the first `?` or `#` (share links carry tracking parameters). Accepts `x`, `@x`, `paypal.me/x`, full URLs.
- `link()` without amount: `https://paypal.me/<handle>`; with amount as in the section above.

<!-- examples:paypal_handle -->
```json
[
  {"input": "maxmuster", "handle": "maxmuster", "link": "https://paypal.me/maxmuster"},
  {"input": " @MaxMuster ", "handle": "MaxMuster", "link": "https://paypal.me/MaxMuster"},
  {"input": "https://www.paypal.me/max42/?country.x=DE&locale.x=de_DE", "handle": "max42", "link": "https://paypal.me/max42"},
  {"input": "paypal.me/max42#top", "handle": "max42", "link": "https://paypal.me/max42"},
  {"input": "max muster", "error": "InvalidHandle"},
  {"input": "?a=b", "error": "InvalidHandle"},
  {"input": "", "error": "InvalidHandle"}
]
```

## IBAN and EPC QR payload (P2-T10)

```dart
Result<String, IbanError> normalizeIban(String input);   // remove all whitespace, upper-case, validate
// IbanError: InvalidFormat, InvalidChecksum
Result<String, EpcError> buildEpcQrPayload({
  required String name, required String iban, String? bic, required Money amount, String remittance = '',
});
// EpcError: InvalidName, InvalidIban(IbanError), InvalidBic, NotEur, AmountOutOfRange, RemittanceTooLong, PayloadTooLarge(int bytes)
```

- **IBAN:** `^[A-Z]{2}[0-9]{2}[A-Z0-9]{11,30}$` (total 15–34). Mod-97: move the first 4 chars to the end,
  letters → numbers (A=10 … Z=35), compute the remainder mod 97 piecewise (no BigInt needed), and it must
  equal 1.
- **BIC (optional):** trim and upper-case; `^[A-Z]{6}[A-Z0-9]{2}([A-Z0-9]{3})?$`; empty → omitted.
- **Name:** trimmed, 1–70 chars. **Remittance:** trimmed, ≤ 140 chars. **Amount:** EUR only;
  1 ≤ cents ≤ 99999999999.
- **Payload** (EPC069-12, version 002, UTF-8): these 11 lines, joined with `\n`, no trailing newline:
  `BCD`, `002`, `1`, `SCT`, BIC or empty, name, IBAN, `EUR` + amount with 2 decimals, purpose (empty),
  structured ref (empty), remittance text.
- Payload ≤ 331 UTF-8 bytes, else `PayloadTooLarge`, checked last (after all field checks).

<!-- examples:iban -->
```json
[
  {"input": "DE89370400440532013000",        "result": "DE89370400440532013000"},
  {"input": "de89 3704 0044 0532 0130 00",   "result": "DE89370400440532013000"},
  {"input": "GB82WEST12345698765432",        "result": "GB82WEST12345698765432"},
  {"input": "DE89370400440532013001",        "error": "InvalidChecksum"},
  {"input": "DE8937",                        "error": "InvalidFormat"}
]
```

<!-- examples:epc -->
```json
[
  {"name": "Max Mustermann", "iban": "DE89 3704 0044 0532 0130 00", "cents": 1234, "remittance": "mitlio: Urlaub",
   "payload": "BCD\n002\n1\nSCT\n\nMax Mustermann\nDE89370400440532013000\nEUR12.34\n\n\nmitlio: Urlaub"},
  {"name": "Max Mustermann", "iban": "DE89370400440532013000", "bic": "cobadeffxxx", "cents": 5,
   "payload": "BCD\n002\n1\nSCT\nCOBADEFFXXX\nMax Mustermann\nDE89370400440532013000\nEUR0.05\n\n\n"}
]
```

## Rides — the private taxometer (P3r-T01, P3r-T02)

A **ride** is one logged drive, such as today's commute. Rides are cheap to log and are later aggregated into
expenses per driver and period ("Abrechnen für Oktober"). All costs reuse the trip calculator, so a ride and a
one-off trip with the same inputs always cost the same.

```dart
enum FuelType { petrol, diesel, electric, other }

final class Vehicle {                // value equality
  final String id; final String name; final FuelType fuelType;
  final int consumptionMilliPer100km;  // l or kWh per 100 km × 1000, > 0
  final int wearMilliPerKm;            // ≥ 0, default 0
  final int? kmRateMilliPerKm;         // if set, rides with this vehicle default to km-rate mode
}

final class RideTemplate {           // "Arbeit", "Training" … — defaults for 2-tap logging
  final String id; final String name; final int distanceMeters; final bool roundTrip;
  final String vehicleId; final String? defaultDriverId; final Set<String> defaultPassengerIds;
  final int tollsCents;
}

final class Ride {
  final String id; final DateTime date;     // calendar date: only y/m/d are used (time ignored)
  final int distanceMeters; final bool roundTrip; final int tollsCents;
  final String vehicleId; final String driverId; final Set<String> passengerIds;
  final bool driverCounts;
  final int pricePerUnitMilli;              // frozen when the ride is logged (fuel price of that day)
  final bool useKmRate;                     // true → vehicle.kmRateMilliPerKm must be set
}

Result<TripCost, TripError> rideCost(Ride ride, Vehicle vehicle, Currency currency, List<Member> members);
```

- `rideCost` builds a `TripInput` from ride and vehicle: `Consumption(vehicle.consumption, ride.price,
  wearMilliPerKm: vehicle.wear)`, or `KmRate(vehicle.kmRate!)` if `useKmRate`. It then calls `computeTripCost`.
  `useKmRate` without a vehicle km rate → new `TripError` variant `MissingKmRate`.
- A mismatch between `ride.vehicleId` and `vehicle.id` → `ArgumentError`.

### Aggregation

```dart
sealed class RidePeriod { }          // Day(date) | Week(isoYear, isoWeek) | Month(year, month) | Custom(from, to)
final class RideAggregate {
  final String driverId; final RidePeriod period; final List<String> rideIds;   // rideIds in (date, id) order
  final int totalCents; final Map<String, int> shares;                          // every member a key
}
Result<List<RideAggregate>, TripError> aggregateRides({
  required Iterable<Ride> rides, required Map<String, Vehicle> vehicles, required Currency currency,
  required List<Member> members, required RidePeriod period,
});
```

- Only rides whose date falls in `period` count. `Week` is the ISO-8601 week (Monday start). `Custom` is
  inclusive on both ends.
- Group by `driverId`: one aggregate per driver who drove in the period. Drivers are ordered by
  `tieOrder(members)`.
- **Per-ride fairness:** `shares[m] = Σ over rides of rideCost(ride).shares[m]`, and
  `totalCents = Σ rideCost(ride).totalCents`. The total is **not** re-allocated, so every ride is split exactly
  as if it had been entered on its own.
- The first ride error wins (rides in (date, id) order).
- Guarantees: `Σ aggregates.totalCents == Σ rideCost(r).totalCents`; per aggregate `Σ shares == totalCents`;
  deterministic.
- `rideAggregateToExpense({id, title, date, aggregate, members})` → `Expense.create` with payer = driver
  (totalCents) and `ExactSplit(shares)`. The title is the caller's job (l10n).

<!-- examples:rides -->
```json
{
  "vehicle": {"id": "golf", "consumption": 6500, "wear": 0},
  "members": ["A", "B", "C"],
  "rides": [
    {"id": "r1", "date": "2026-10-05", "distanceMeters": 20000, "roundTrip": true, "driver": "A",
     "passengers": ["B"], "driverCounts": true, "price": 1799},
    {"id": "r2", "date": "2026-10-06", "distanceMeters": 20000, "roundTrip": true, "driver": "B",
     "passengers": ["A", "C"], "driverCounts": true, "price": 1759},
    {"id": "r3", "date": "2026-10-07", "distanceMeters": 20000, "roundTrip": true, "driver": "A",
     "passengers": ["B", "C"], "driverCounts": true, "price": 1799}
  ],
  "period": {"month": [2026, 10]},
  "rideCosts": {"r1": 468, "r2": 457, "r3": 468},
  "aggregates": [
    {"driver": "A", "rideIds": ["r1", "r3"], "total": 936, "shares": {"A": 390, "B": 390, "C": 156}},
    {"driver": "B", "rideIds": ["r2"],       "total": 457, "shares": {"A": 153, "B": 152, "C": 152}}
  ]
}
```

Check: 40 km × 6.5 l/100 km = 2.6 l. At 1.799 € that is 4.6774 € → 468 ct. At 1.759 € it is 4.5734 € → 457 ct.
- r1 (A, B): 234/234.
- r3 (A, B, C): 156/156/156.
- So A gets 234 + 156 = 390 for the driver-A aggregate.
- r2 (B, A, C in tie order A, B, C): 153/152/152.

## Recurring expenses (P9-T03)

`RecurrenceRule` (`packages/domain/lib/src/recurring/recurrence_rule.dart`) is the pure date engine for recurring
expenses. It only produces dates; creating the expense from a due date is the caller's job.

- Rule = `start`, `frequency` (daily, weekly, monthly, yearly), `interval` (>= 1, every N units), optional inclusive
  `end` (not before `start`). Only the calendar date counts; results are UTC midnight.
- Monthly/yearly keep the day of `start` and clamp to the month end. Every date is computed from `start`, not from the
  previous date, so 31 Jan -> 28 Feb -> 31 Mar -> 30 Apr; 29 Feb yearly -> 28 Feb in non-leap years.
- `dueOccurrences(lastGenerated, today, maxCount = 12)`: dates after `lastGenerated` (exclusive; `null` = none yet) up to
  `today` (inclusive). If more than `maxCount` are due (long offline time) only the newest `maxCount` are returned.
- Errors: `InvalidInterval`, `EndBeforeStart`.

App side (`app/lib/features/recurring/`): a rule is the template of one expense (title, amount in the group currency,
payers, split as persisted for expenses, category) plus the `RecurrenceRule` inputs and `lastGenerated`. Rules are
**local only** in schema v8 (`local_recurring_expenses`): they are not synced, only the expenses they create are. On app
start and on resume `RecurringCatchUpViewModel.run` creates one expense per due date, oldest first, at most 12 per rule;
dates beyond that are skipped and reported. After each expense it records `lastGenerated`; if that fails the expense is
taken back, so a date is never made twice. Pausing skips the dates that pass; resuming does not make them up. Foreign-
currency amounts do not repeat.

## Payment reminders (P9-T04)

`decidePaymentReminder` (`packages/domain/lib/src/reminders/payment_reminder.dart`) is the pure rule behind the opt-in
"you still owe 23,00 EUR in 'Italy trip'" push. Opt-in per user and group (`notification_prefs.payment_reminder_days`,
null = off, otherwise 7, 14 or 30), never on by default. The server job (migration 0022,
`enqueue_payment_reminders`) implements the same rules in SQL over the same inputs; the table below is the contract and
`supabase/tests/database/payment_reminders.sql` repeats its rows.

Inputs: `balanceCents` (the user's net balance in the group, `computeBalances`: negative = owes), `lastActivity` (newest
`created_at` of a live expense or settlement that involves the user), `lastRemindedAt` (null = never), `remindersSent`
(in a row), `now`, `afterDays` (N). Decision, first match wins:

1. `notOwing`: balance >= 0.
2. `belowMinimum`: owes less than 1,00 (`minReminderCents` = 100). No nagging for cents.
3. `tooRecent`: `now - lastActivity` < N days (N x 24 h exactly).
4. `limitReached`: reminded since the last activity (`lastRemindedAt >= lastActivity`) and `remindersSent >= 3`. Any new
   activity involving the user starts the count again.
5. `cooldown`: `now - lastRemindedAt` < N days. At most one reminder per N days.
6. `send`.

`afterDays < 1` throws `ArgumentError`. Amounts are `int` cents, never `double`.

<!-- examples:payment_reminder -->
```json
[
  {"name": "owes 23 EUR for 14 days", "balance": -2300, "lastActivity": "2026-01-01T00:00:00Z", "now": "2026-01-15T00:00:00Z", "afterDays": 14, "decision": "send"},
  {"name": "one minute short of N days", "balance": -2300, "lastActivity": "2026-01-01T00:00:00Z", "now": "2026-01-14T23:59:00Z", "afterDays": 14, "decision": "tooRecent"},
  {"name": "balanced", "balance": 0, "lastActivity": "2026-01-01T00:00:00Z", "now": "2026-03-01T00:00:00Z", "afterDays": 7, "decision": "notOwing"},
  {"name": "gets money back", "balance": 5000, "lastActivity": "2026-01-01T00:00:00Z", "now": "2026-03-01T00:00:00Z", "afterDays": 7, "decision": "notOwing"},
  {"name": "owes 0,99", "balance": -99, "lastActivity": "2026-01-01T00:00:00Z", "now": "2026-03-01T00:00:00Z", "afterDays": 7, "decision": "belowMinimum"},
  {"name": "owes exactly 1,00", "balance": -100, "lastActivity": "2026-01-01T00:00:00Z", "now": "2026-01-08T00:00:00Z", "afterDays": 7, "decision": "send"},
  {"name": "reminded 3 days ago", "balance": -2300, "lastActivity": "2026-01-01T00:00:00Z", "lastRemindedAt": "2026-01-12T00:00:00Z", "remindersSent": 1, "now": "2026-01-15T00:00:00Z", "afterDays": 14, "decision": "cooldown"},
  {"name": "second reminder after N more days", "balance": -2300, "lastActivity": "2026-01-01T00:00:00Z", "lastRemindedAt": "2026-01-15T00:00:00Z", "remindersSent": 1, "now": "2026-01-29T00:00:00Z", "afterDays": 14, "decision": "send"},
  {"name": "third reminder sent, no fourth", "balance": -2300, "lastActivity": "2026-01-01T00:00:00Z", "lastRemindedAt": "2026-02-12T00:00:00Z", "remindersSent": 3, "now": "2026-06-01T00:00:00Z", "afterDays": 14, "decision": "limitReached"},
  {"name": "new activity resets the count", "balance": -2300, "lastActivity": "2026-05-01T00:00:00Z", "lastRemindedAt": "2026-02-12T00:00:00Z", "remindersSent": 3, "now": "2026-05-20T00:00:00Z", "afterDays": 14, "decision": "send"},
  {"name": "new activity, still within N days", "balance": -2300, "lastActivity": "2026-05-10T00:00:00Z", "lastRemindedAt": "2026-02-12T00:00:00Z", "remindersSent": 3, "now": "2026-05-20T00:00:00Z", "afterDays": 14, "decision": "tooRecent"}
]
```

App side: the group's notification settings (`app/lib/features/push/`) have a "Zahlungserinnerung" choice (off, after 7,
14 or 30 days; 14 is preselected when switched on). The push text is the loc-key `push_payment_reminder` (ARB
`pushLocPaymentReminder`: amount, group). The server does not know the simplified debts (they are computed on the
device), so the text names the group and the amount, not the creditor. "Hide amounts" sends the generic body.
Quiet hours apply.

## Weekly digest (P9-T05)

`summarizeWeek` (`packages/domain/lib/src/digest/weekly_digest.dart`) is the pure rule behind the opt-in weekly group
push "This week in 'Italy trip': 5 expenses, 123,40 EUR". Opt-in per user and group (`notification_prefs.weekly_digest`,
default false). The server job (migration 0023, `enqueue_weekly_digests`) implements the same rules in SQL;
`supabase/tests/database/weekly_digests.sql` repeats the table.

Inputs: the live expenses of the group as `DigestEntry(createdAt, amountCents)` (amount in the group currency;
deleted expenses and settlements are not passed) and `now`. The window is the 7 days before `now`: `now - 7 days <
createdAt <= now` (start exclusive, end inclusive). Result: `count` and `totalCents` (sum of the amounts, `int` cents).
`shouldSend` is `count > 0`: **no empty digests**. Negative amounts throw `ArgumentError`.

<!-- examples:weekly_digest -->
```json
[
  {"name": "no expenses", "now": "2026-01-11T17:00:00Z", "entries": [], "count": 0, "total": 0, "send": false},
  {"name": "two in the window", "now": "2026-01-11T17:00:00Z", "entries": [{"at": "2026-01-05T10:00:00Z", "cents": 4200}, {"at": "2026-01-10T09:00:00Z", "cents": 1234}], "count": 2, "total": 5434, "send": true},
  {"name": "older than 7 days is left out", "now": "2026-01-11T17:00:00Z", "entries": [{"at": "2026-01-04T16:59:59Z", "cents": 999}, {"at": "2026-01-10T09:00:00Z", "cents": 100}], "count": 1, "total": 100, "send": true},
  {"name": "window start is exclusive", "now": "2026-01-11T17:00:00Z", "entries": [{"at": "2026-01-04T17:00:00Z", "cents": 500}], "count": 0, "total": 0, "send": false},
  {"name": "window end is inclusive", "now": "2026-01-11T17:00:00Z", "entries": [{"at": "2026-01-11T17:00:00Z", "cents": 500}], "count": 1, "total": 500, "send": true},
  {"name": "future entries are left out", "now": "2026-01-11T17:00:00Z", "entries": [{"at": "2026-01-11T17:00:01Z", "cents": 500}], "count": 0, "total": 0, "send": false}
]
```

App side: a "Wochenübersicht" switch in the group's notification settings, off by default. The push text is the loc-key
`push_weekly_digest` (ARB `pushLocWeeklyDigest`: count, amount, group); "hide amounts" sends the generic body, quiet
hours apply. Sent Sundays at 17:00 UTC (conservative default, evening in Germany).

## Car catalog (P9-T09)

The vehicle form suggests cars from a bundled catalog built offline from the EEA CO2 monitoring data
(`docs/car-catalog.md`). Pure functions in `packages/domain/lib/src/rides/car_catalog.dart`.

- A `CarCatalogEntry` is one (make, model, fuel, engine in 100 cm3, power in 5 kW) variant with the
  **manufacturer (WLTP) consumption** in thousandths of l or kWh per 100 km. Fuel is petrol, diesel or electric;
  mild/full hybrids are petrol/diesel with `hybrid: true`. Plug-in hybrids are not catalogued (WLTP values far too
  optimistic).
- Search: query folded (case, umlauts, accents, punctuation to spaces: `Citroen` = `Citroën`, `id3` = `ID.3`), at least
  2 characters. Every typed word must be a prefix of a word of make, model or a make alias (`volkswagen` for VW,
  `mercedes` for Mercedes-Benz), or of the model/"make model" with spaces removed. Ranking: model or "make model"
  starts with the whole query first, then shorter model names, then name, fuel (petrol, petrol hybrid, diesel, diesel
  hybrid, electric), engine, power. At most `limit` (5) hits, one per (name, fuel) before a second variant.
- **Realistic value** (`realisticConsumptionMilli`): `wltp x 1.20`, rounded half up, only for petrol and diesel
  (also hybrids). `realWorldGapPercent = 20` is the ICCT/EU Commission real-world gap estimate (SWD(2024) 59: 23.7 %
  petrol, 18.1 % diesel in 2021; ICCT 2025: about 20 %). Electric and other fuels: no sourced factor, `null`.
  It is always shown as an estimate, never as an official value.

Examples: petrol 5600 -> 6720; diesel 4500 -> 5400; 3 -> 4 (3.6); 2 -> 2 (2.4); 5 -> 6 (6.0).

## Vehicle extra cost per km (PU-T03)

Turns what a user knows about the real costs of a car into `wearMilliPerKm` (ADR-25 §3). File
`rides/vehicle_cost.dart`.

```dart
enum CostCategory { insurance, vehicleTax, maintenance, tyres, repairs, loan, depreciation, parking, other }
//   running (by km): maintenance, tyres, repairs, depreciation      fixed: the rest (`other` is fixed)
enum CostBasis { running, full }            // default in the UI: running
enum CostPeriod { month, year }
final class CostEntry { final int amountCents; final CostPeriod period; }
final class Depreciation { final int purchaseCents, resaleCents, keepYears; }
final class VehicleCostProfile { final int annualKm; final Currency currency;
                                 final Map<CostCategory, CostEntry> costs; final Depreciation? depreciation; }
final class VehicleExtraCost { final int wearMilliPerKm; final Map<CostCategory, int> breakdownMilliPerKm; }
Result<VehicleExtraCost, VehicleCostError> vehicleExtraCostPerKm(VehicleCostProfile profile, CostBasis basis);
// VehicleCostError: NonPositiveAnnualKm, VehicleCostNegativeValue(field), InvalidDepreciation
```

- Annual cost per category: `month` x 12, `year` x 1. Depreciation = `roundHalfUp((purchase - resale) / keepYears)`
  per year and replaces a `depreciation` entry in `costs`.
- Counted categories: `running` basis = running categories only; `full` = all. Missing categories count as 0.
- `wearMilliPerKm = roundHalfUp(sumAnnualCents x 10^(3 - minorUnits) / annualKm)` (BigInt).
- `breakdownMilliPerKm` = `allocate(wearMilliPerKm, annualCentsPerCategory)` in `CostCategory` order (largest
  remainder, ties by that order), so the values sum to `wearMilliPerKm`. All counted categories are present. If every
  weight is 0, all values are 0.
- Validation order (first failure wins): `annualKm <= 0` -> `NonPositiveAnnualKm`; negative `costs` amount (enum
  order) or negative depreciation price -> `VehicleCostNegativeValue(name)` (`depreciation` for the latter);
  `keepYears <= 0` or `resale > purchase` -> `InvalidDepreciation`. Result above `Money.maxAbsCents` throws
  `MoneyOverflow`.

<!-- examples:vehicle_cost -->
```json
[
  {"name": "running basis", "annualKm": 15000, "currency": "EUR", "basis": "running",
   "costs": {"maintenance": [4000, "month"], "tyres": [12000, "year"], "insurance": [60000, "year"], "vehicleTax": [20000, "year"]},
   "depreciation": [3000000, 1500000, 5],
   "wear": 240, "breakdown": {"maintenance": 32, "tyres": 8, "repairs": 0, "depreciation": 200}},
  {"name": "full basis, largest remainder", "annualKm": 15000, "currency": "EUR", "basis": "full",
   "costs": {"maintenance": [4000, "month"], "tyres": [12000, "year"], "insurance": [60000, "year"], "vehicleTax": [20000, "year"]},
   "depreciation": [3000000, 1500000, 5],
   "wear": 293, "breakdown": {"insurance": 40, "vehicleTax": 13, "maintenance": 32, "tyres": 8, "repairs": 0,
                              "loan": 0, "depreciation": 200, "parking": 0, "other": 0}},
  {"name": "monthly amount", "annualKm": 12000, "currency": "EUR", "basis": "full",
   "costs": {"insurance": [10000, "month"]}, "wear": 100,
   "breakdown": {"insurance": 100, "vehicleTax": 0, "maintenance": 0, "tyres": 0, "repairs": 0, "loan": 0,
                 "depreciation": 0, "parking": 0, "other": 0}},
  {"name": "rounds half up", "annualKm": 20, "currency": "EUR", "basis": "running",
   "costs": {"tyres": [5, "year"]}, "wear": 3, "breakdown": {"maintenance": 0, "tyres": 3, "repairs": 0, "depreciation": 0}},
  {"name": "nothing entered", "annualKm": 10000, "currency": "EUR", "basis": "running", "costs": {}, "wear": 0,
   "breakdown": {"maintenance": 0, "tyres": 0, "repairs": 0, "depreciation": 0}},
  {"name": "JPY has no minor units", "annualKm": 10000, "currency": "JPY", "basis": "running",
   "costs": {"tyres": [50000, "year"]}, "wear": 5000,
   "breakdown": {"maintenance": 0, "tyres": 5000, "repairs": 0, "depreciation": 0}},
  {"name": "annual km zero", "annualKm": 0, "currency": "EUR", "basis": "running", "costs": {}, "error": "NonPositiveAnnualKm()"},
  {"name": "negative cost", "annualKm": 10000, "currency": "EUR", "basis": "running",
   "costs": {"tyres": [-1, "year"]}, "error": "VehicleCostNegativeValue(tyres)"},
  {"name": "resale above purchase", "annualKm": 10000, "currency": "EUR", "basis": "running",
   "costs": {}, "depreciation": [100, 200, 5], "error": "InvalidDepreciation()"}
]
```

Check: running = 48000 + 12000 + 300000 = 360000 ct/year; x 10 / 15000 = 240 milli = 0.24 EUR/km.

## Operating-cost check (PU-T15)

Inline, non-blocking hints for a computed trip (ADR-25 §3). File `trip/operating_cost_check.dart`. Never a dialog,
never prevents saving; the UI shows a hint at most once per trip/car until the choice changes. Wording is
"Keine Rechtsberatung" and reviewed by the owner before release.

```dart
OperatingCostCheck operatingCostCheck(TripInput input, TripCost cost,
    {int? runningWearMilliPerKm, int? operatingMilliPerKm, int implausibleMilliPerKm = 1000});
final class OperatingCostCheck { final int passengersPayCents; final int? operatingCostCents;
                                 final List<PlausibilityIssue> plausibility;
                                 bool get exceedsOperatingCost; bool get hasHint; }
enum PlausibilityIssue { costPerKmTooHigh, consumptionTooHigh }
```

- `passengersPayCents` = sum of `cost.shares` of `input.passengerIds` (the driver's own share is not paid by
  anyone else).
- Operating cost (PBefG §1 Abs. 2 Nr. 1) = `fuel + wear_running`. Consumption mode: `wear_running` =
  `roundHalfUp(d x min(runningWear, wear) / (1000 x k))` with the trip distance `d`; `runningWearMilliPerKm == null`
  means the whole wear is running. Km-rate mode: only if `operatingMilliPerKm` is given (same formula), else
  `operatingCostCents == null` and no PBefG hint. **Tolls and ferry are not part of it**: passengers who pay them
  can trigger the hint (conservative choice, owner to confirm).
- `exceedsOperatingCost` = `operatingCostCents != null && passengersPayCents > operatingCostCents`. Hence it never
  fires with running-basis wear and no extras (passengers pay at most fuel + wear).
- Plausibility: `costPerKmTooHigh` when `totalCents x k x 1000 > implausibleMilliPerKm x d` (strictly more than
  1 major unit per km by default; callers scale it for non-euro currencies); `consumptionTooHigh` when
  consumption mode and `consumptionMilliPer100km > 30000`.

<!-- examples:operating_cost -->
```json
[
  {"name": "running-only wear, driver free: equal, no hint",
   "input": {"distanceMeters": 250000, "consumption": 6500, "price": 1799, "wear": 50, "driver": "A", "passengers": ["B", "C"], "driverCounts": false},
   "pay": 4173, "operating": 4173, "exceeds": false, "plausibility": []},
  {"name": "full-basis wear above running wear",
   "input": {"distanceMeters": 250000, "consumption": 6500, "price": 1799, "wear": 50, "runningWear": 20, "driver": "A", "passengers": ["B", "C"], "driverCounts": false},
   "pay": 4173, "operating": 3423, "exceeds": true, "plausibility": []},
  {"name": "driver pays a share too",
   "input": {"distanceMeters": 250000, "consumption": 6500, "price": 1799, "wear": 50, "runningWear": 20, "driver": "A", "passengers": ["B", "C"], "driverCounts": true},
   "pay": 2782, "operating": 3423, "exceeds": false, "plausibility": []},
  {"name": "tolls paid by passengers",
   "input": {"distanceMeters": 250000, "consumption": 6500, "price": 1799, "tolls": 1150, "driver": "A", "passengers": ["B"], "driverCounts": false},
   "pay": 4073, "operating": 2923, "exceeds": true, "plausibility": []},
  {"name": "consumption typo",
   "input": {"distanceMeters": 250000, "consumption": 32000, "price": 1799, "driver": "A", "passengers": ["B"], "driverCounts": false},
   "pay": 14392, "operating": 14392, "exceeds": false, "plausibility": ["consumptionTooHigh"]},
  {"name": "km rate with reference, too high",
   "input": {"distanceMeters": 10000, "kmRate": 1200, "operatingMilliPerKm": 250, "driver": "A", "passengers": ["B"], "driverCounts": false},
   "pay": 1200, "operating": 250, "exceeds": true, "plausibility": ["costPerKmTooHigh"]},
  {"name": "km rate without reference",
   "input": {"distanceMeters": 250000, "kmRate": 300, "driver": "A", "passengers": ["B"], "driverCounts": false},
   "pay": 7500, "operating": null, "exceeds": false, "plausibility": []}
]
```

## HLC

Hybrid logical clock for sync `updated_at` (`Hlc`, `packages/domain/lib/src/sync/hlc.dart`).

- `Hlc {wallMillis, counter, nodeId}`; order: wall, then counter, then nodeId.
- String: `<ISO8601 UTC ms>-<counter, 4 digits>-<nodeId>`, e.g. `2026-01-01T00:00:00.000Z-0000-a`. Years 0000..9999,
  so **string order == `compareTo` order**. `Hlc.parse` is the inverse; bad input → `HlcInvalidFormat`.
- `Hlc.send(last, now)`: `wall = max(last.wall, now)`; counter `0` if `now > last.wall`, else `last.counter + 1`.
  Node id from `last`.
- `Hlc.receive(local, remote, now, maxDriftMillis = 60000)`: `wall = max(local.wall, remote.wall, now)`; counter `0`
  if `now` is strictly the largest, else `max(counters of the inputs sharing wall) + 1`. Node id from `local`.
  The result is strictly greater than both inputs.
- `remote.wall - now > maxDriftMillis` → `ClockDrift` (nothing adopted). Counter would exceed 9999 → `CounterOverflow`.

<!-- examples:hlc -->
```json
[
  {"op": "send", "last": "2026-01-01T00:00:00.000Z-0000-a", "now": 1767225600000,
   "ok": "2026-01-01T00:00:00.000Z-0001-a"},
  {"op": "send", "last": "2026-01-01T00:00:00.000Z-0005-a", "now": 1767225600001,
   "ok": "2026-01-01T00:00:00.001Z-0000-a"},
  {"op": "send", "last": "2026-01-01T00:00:00.010Z-0003-a", "now": 1767225600000,
   "ok": "2026-01-01T00:00:00.010Z-0004-a"},
  {"op": "send", "last": "2026-01-01T00:00:00.000Z-9999-a", "now": 1767225600000,
   "error": "CounterOverflow"},
  {"op": "receive", "local": "2026-01-01T00:00:00.000Z-0002-a", "remote": "2026-01-01T00:00:00.000Z-0007-b",
   "now": 1767225600000, "ok": "2026-01-01T00:00:00.000Z-0008-a"},
  {"op": "receive", "local": "2026-01-01T00:00:00.000Z-0002-a", "remote": "2026-01-01T00:00:00.005Z-0007-b",
   "now": 1767225600000, "ok": "2026-01-01T00:00:00.005Z-0008-a"},
  {"op": "receive", "local": "2026-01-01T00:00:00.009Z-0002-a", "remote": "2026-01-01T00:00:00.005Z-0007-b",
   "now": 1767225600000, "ok": "2026-01-01T00:00:00.009Z-0003-a"},
  {"op": "receive", "local": "2026-01-01T00:00:00.009Z-0002-a", "remote": "2026-01-01T00:00:00.005Z-0007-b",
   "now": 1767225600100, "ok": "2026-01-01T00:00:00.100Z-0000-a"},
  {"op": "receive", "local": "2026-01-01T00:00:00.000Z-0000-a", "remote": "2026-01-01T00:01:00.000Z-0000-b",
   "now": 1767225600000, "ok": "2026-01-01T00:01:00.000Z-0001-a"},
  {"op": "receive", "local": "2026-01-01T00:00:00.000Z-0000-a", "remote": "2026-01-01T00:01:00.001Z-0000-b",
   "now": 1767225600000, "error": "ClockDrift"},
  {"op": "receive", "local": "2026-01-01T00:00:00.000Z-9999-a", "remote": "2026-01-01T00:00:00.000Z-0000-b",
   "now": 1767225600000, "error": "CounterOverflow"},
  {"op": "parse", "input": "2026-01-01T00:00:00.000Z-0000-a", "ok": "2026-01-01T00:00:00.000Z-0000-a"},
  {"op": "parse", "input": "2026-01-01T00:00:00.000Z-0000-4b1e-uuid", "ok": "2026-01-01T00:00:00.000Z-0000-4b1e-uuid"},
  {"op": "parse", "input": "2026-02-31T00:00:00.000Z-0000-a", "error": "HlcInvalidFormat"},
  {"op": "parse", "input": "2026-01-01T00:00:00.000Z-0000-", "error": "HlcInvalidFormat"},
  {"op": "parse", "input": "2026-01-01T00:00:00Z-0000-a", "error": "HlcInvalidFormat"},
  {"op": "parse", "input": "garbage", "error": "HlcInvalidFormat"}
]
```

## Sync merge

Which version of an aggregate wins on pull (`decide`, `mergeAggregate`, `packages/domain/lib/src/sync/merge.dart`).
Pure last-write-wins on the root's `updated_at` HLC (ADR-07).

- `SyncVersion {updatedAt: Hlc, deletedAt: DateTime?}`; `deletedAt != null` is a tombstone. A tombstone is a version
  like any other: a newer restore beats an older delete and vice versa.
- `decide(local?, remote, pendingLocal?)`:
  - `pendingLocal` (unpushed outbox op) set: `pendingLocal > remote` -> `keepLocal` (the push will win); otherwise
    `applyRemoteDropPending`.
  - no pending, no local row -> `applyRemote`; `remote > local` -> `applyRemote`; `remote < local` -> `keepLocal`;
    equal HLC -> `same` (replay is a no-op).
- An expense aggregate is `{expense, payers, shares}`: children follow the root decision and are replaced as a unit
  (`mergeAggregate`); no per-child merge.
- Convergence: applying any permutation of versions yields the max HLC; applying a version twice changes nothing.

Rows: `local`/`remote`/`pending` are HLC strings (`null` = absent); `localDeleted`/`remoteDeleted` mark tombstones.

<!-- examples:sync_merge -->
```json
[
  {"name": "no local row", "local": null, "remote": "2026-01-01T00:00:00.001Z-0000-a", "decision": "applyRemote"},
  {"name": "remote newer wall", "local": "2026-01-01T00:00:00.000Z-0000-a", "remote": "2026-01-01T00:00:00.001Z-0000-b",
   "decision": "applyRemote"},
  {"name": "remote newer counter", "local": "2026-01-01T00:00:00.000Z-0001-a", "remote": "2026-01-01T00:00:00.000Z-0002-a",
   "decision": "applyRemote"},
  {"name": "remote newer node id tiebreak", "local": "2026-01-01T00:00:00.000Z-0001-a", "remote": "2026-01-01T00:00:00.000Z-0001-b",
   "decision": "applyRemote"},
  {"name": "local newer", "local": "2026-01-01T00:00:00.002Z-0000-a", "remote": "2026-01-01T00:00:00.001Z-0000-b",
   "decision": "keepLocal"},
  {"name": "equal HLC is a replay", "local": "2026-01-01T00:00:00.000Z-0000-a", "remote": "2026-01-01T00:00:00.000Z-0000-a",
   "decision": "same"},
  {"name": "newer restore beats older delete", "local": "2026-01-01T00:00:00.000Z-0000-a", "localDeleted": true,
   "remote": "2026-01-01T00:00:00.001Z-0000-b", "decision": "applyRemote"},
  {"name": "newer delete beats older edit", "local": "2026-01-01T00:00:00.000Z-0000-a",
   "remote": "2026-01-01T00:00:00.001Z-0000-b", "remoteDeleted": true, "decision": "applyRemote"},
  {"name": "older delete loses to local edit", "local": "2026-01-01T00:00:00.002Z-0000-a",
   "remote": "2026-01-01T00:00:00.001Z-0000-b", "remoteDeleted": true, "decision": "keepLocal"},
  {"name": "equal HLC tombstones", "local": "2026-01-01T00:00:00.000Z-0000-a", "localDeleted": true,
   "remote": "2026-01-01T00:00:00.000Z-0000-a", "remoteDeleted": true, "decision": "same"},
  {"name": "pending newer than remote", "local": "2026-01-01T00:00:00.003Z-0000-a",
   "remote": "2026-01-01T00:00:00.001Z-0000-b", "pending": "2026-01-01T00:00:00.003Z-0000-a", "decision": "keepLocal"},
  {"name": "pending older than remote", "local": "2026-01-01T00:00:00.000Z-0000-a",
   "remote": "2026-01-01T00:00:00.002Z-0000-b", "pending": "2026-01-01T00:00:00.001Z-0000-a",
   "decision": "applyRemoteDropPending"},
  {"name": "pending equal to remote (own echo)", "local": "2026-01-01T00:00:00.001Z-0000-a",
   "remote": "2026-01-01T00:00:00.001Z-0000-a", "pending": "2026-01-01T00:00:00.001Z-0000-a",
   "decision": "applyRemoteDropPending"},
  {"name": "pending without local row, newer", "local": null,
   "remote": "2026-01-01T00:00:00.001Z-0000-b", "pending": "2026-01-01T00:00:00.002Z-0000-a", "decision": "keepLocal"}
]
```
