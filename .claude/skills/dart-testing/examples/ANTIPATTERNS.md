# Anti-pattern examples

## 1. Do not expose private methods for tests

### Bad — production API widened only for tests

```dart
class Invoice {
  // Was private; made public so tests can call it.
  int calculateRoundingAdjustment(int cents) {
    // complex logic
    return 0;
  }

  int total() {
    // uses calculateRoundingAdjustment(...)
    return 0;
  }
}
```

```dart
test('rounding adjustment uses bankers rounding', () {
  final invoice = Invoice();
  expect(invoice.calculateRoundingAdjustment(105), 0);
});
```

The test couples to an implementation detail and makes refactoring harder.

### Good A — test through observable behavior

```dart
test('invoice total applies the required rounding rule', () {
  final invoice = Invoice.withLines([line(costCents: 105)]);

  final total = invoice.total();

  expect(total, 105); // expected domain outcome for this scenario
});
```

### Good B — extract a missing abstraction when the private logic is independently complex

```dart
class MoneyRoundingPolicy {
  int round(int cents) {
    // complex, domain-significant algorithm
    return cents;
  }
}
```

Now `MoneyRoundingPolicy` has its own client-facing contract and can be tested directly.

---

## 2. Do not expose private state for tests

### Bad

```dart
class RateLimiter {
  final List<DateTime> _accepted = [];

  // Added only to make tests possible.
  List<DateTime> get acceptedForTesting => List.unmodifiable(_accepted);
}
```

### Good

Assert the behavior clients care about:

```dart
test('the fourth request inside the window is rejected', () {
  final limiter = RateLimiter(maxRequests: 3, window: const Duration(minutes: 1));
  final now = DateTime.utc(2030, 1, 1, 12);
  limiter.tryAcquire(now);
  limiter.tryAcquire(now);
  limiter.tryAcquire(now);

  final allowed = limiter.tryAcquire(now);

  expect(allowed, isFalse);
});
```

---

## 3. Do not leak domain logic into expected-value calculations

Production:

```dart
int loyaltyPointsFor(int spendCents) {
  // business rule
  return spendCents ~/ 100;
}
```

### Bad

```dart
test('loyalty points', () {
  const spend = 1250;
  final expected = spend ~/ 100; // duplicates the production rule

  final actual = loyaltyPointsFor(spend);

  expect(actual, expected);
});
```

### Good

```dart
test('twelve dollars and fifty cents earns twelve loyalty points', () {
  expect(loyaltyPointsFor(1250), 12);
});
```

Expected outcomes should come from the requirement/example, not by reimplementing the same algorithm in test code.

---

## 4. Do not add test-mode branches to production code

### Bad

```dart
class AuditLogger {
  AuditLogger({this.testing = false});

  final bool testing;

  Future<void> write(String message) async {
    if (testing) return;
    await File('/var/log/app.log').writeAsString(message);
  }
}
```

The production class now contains a path whose only purpose is testing.

### Good

Separate the effect behind a real architectural boundary when the application genuinely needs that abstraction:

```dart
abstract interface class AuditSink {
  Future<void> write(String message);
}

class FileAuditSink implements AuditSink {
  @override
  Future<void> write(String message) async {
    await File('/var/log/app.log').writeAsString(message);
  }
}
```

Tests can use a fake/spy `AuditSink`; production has no `testing` branch.

Do not invent an interface solely because mocking is fashionable. The abstraction should represent a real boundary/responsibility.

---

## 5. Do not partially mock a concrete class that mixes logic and I/O

### Bad design

```dart
class DeliveryStatistics {
  Future<List<Delivery>> fetchDeliveries(String customerId) async {
    // HTTP call
    throw UnimplementedError();
  }

  Future<int> totalWeight(String customerId) async {
    final deliveries = await fetchDeliveries(customerId);
    return deliveries.fold(0, (sum, d) => sum + d.weightGrams);
  }
}
```

A partial mock that overrides `fetchDeliveries` to test `totalWeight` preserves the design problem: calculation and external communication share one class.

### Good — split responsibilities

```dart
class DeliveryWeightCalculator {
  int total(Iterable<Delivery> deliveries) {
    return deliveries.fold(0, (sum, d) => sum + d.weightGrams);
  }
}

abstract interface class DeliverySource {
  Future<List<Delivery>> fetchFor(String customerId);
}
```

Unit-test `DeliveryWeightCalculator` with values. Cover `DeliverySource` and orchestration at the appropriate integration boundary.

---

## 6. Time: avoid ambient mutable clocks

### Bad — shared global time

```dart
class AppClock {
  static DateTime Function() now = DateTime.now;
}

class Trial {
  bool isExpired() => AppClock.now().isAfter(expiresAt);
  Trial(this.expiresAt);
  final DateTime expiresAt;
}
```

Tests that mutate `AppClock.now` share state and can interfere with each other.

### Better — pass time as a value into domain logic

```dart
class Trial {
  Trial(this.expiresAt);
  final DateTime expiresAt;

  bool isExpiredAt(DateTime now) => now.isAfter(expiresAt);
}
```

```dart
test('trial is expired after its expiry instant', () {
  final trial = Trial(DateTime.utc(2030, 1, 1));

  final expired = trial.isExpiredAt(DateTime.utc(2030, 1, 2));

  expect(expired, isTrue);
});
```

### Boundary compromise — clock service outside, value inside

```dart
abstract interface class Clock {
  DateTime now();
}

class TrialController {
  TrialController(this.clock);
  final Clock clock;

  bool isExpired(Trial trial) => trial.isExpiredAt(clock.now());
}
```

The orchestration boundary reads the clock once and passes a plain `DateTime` to domain logic.

---

## 7. Do not chase coverage with trivial tests

### Bad suite additions

```dart
test('id getter returns id', () { /* ... */ });
test('constructor stores email', () { /* ... */ });
test('enum has three values', () { /* ... */ });
```

These can increase coverage while adding almost no protection against meaningful regressions.

### Good response to a coverage gap

Ask what untested **behavior** lives in the uncovered region. Add a test only if the region contains a meaningful decision, invariant, transformation, error path, or contract. Otherwise leave it uncovered.

---

## 8. Do not assert exact internal SQL/text/log formatting unless it is a contract

### Bad

```dart
test('repository generates expected SQL', () {
  final repository = CustomerRepository(driver);

  repository.find('42');

  expect(
    driver.lastSql,
    'SELECT * FROM customers WHERE id = 42',
  );
});
```

Equivalent SQL, parameterization, ORM changes, or schema refactors can break the test without breaking behavior.

### Good

Against the real managed database, arrange a row, call the application/repository path, and assert the returned/persisted domain result.

Exact text assertions are justified only when the text itself is an externally consumed contract.

---

## 9. Do not use sleeps as synchronization

### Bad

```dart
test('event eventually arrives', () async {
  service.start();
  await Future<void>.delayed(const Duration(seconds: 1));
  expect(events, isNotEmpty);
});
```

This is slow and timing-sensitive.

### Good

Await the completion signal the production API already exposes, or use a controllable fake/stream and `expectLater`:

```dart
test('starting the service emits ready', () async {
  final service = buildService();

  final ready = expectLater(service.events, emits(ServiceEvent.ready));
  await service.start();

  await ready;
});
```

If no completion signal exists, first decide whether the production API is missing a useful observable rather than papering over the gap with a delay.

### Good — when time itself is the behavior, control it with `fakeAsync`

Production:

```dart
class Debouncer {
  Debouncer(this.delay);
  final Duration delay;
  Timer? _timer;

  void call(void Function() action) {
    _timer?.cancel();
    _timer = Timer(delay, action);
  }
}
```

```dart
import 'package:fake_async/fake_async.dart';

test('only the last call within the delay window runs', () {
  fakeAsync((async) {
    final debouncer = Debouncer(const Duration(milliseconds: 300));
    final runs = <int>[];

    debouncer(() => runs.add(1));
    async.elapse(const Duration(milliseconds: 100));
    debouncer(() => runs.add(2));
    async.elapse(const Duration(milliseconds: 300));

    expect(runs, [2]);
  });
});
```

The test runs in microseconds, is deterministic, and reads as a timeline. Inside `fakeAsync`, every `Timer`, `Future.delayed`, `Stream.periodic`, `.timeout`, and microtask is paused until you move time:

- `async.elapse(duration)` — advance fake time, firing timers and microtasks due in that window, in order.
- `async.flushMicrotasks()` — drain pending microtasks without moving time (a plain `await` chain).
- `async.flushTimers()` — run every pending timer until none remain (default cap: one hour of fake time; pass `flushPeriodicTimers: false` to leave `Stream.periodic` alone).
- `async.pendingTimers` / `periodicTimerCount` / `nonPeriodicTimerCount` — assert that a cancelled timer is really gone.
- `fakeAsync(callback, initialTime: ...)` plus `package:clock` — `clock.now()` and `clock.stopwatch()` follow fake time, so code that reads the clock through `package:clock` needs no injected `Clock`.

Rules of thumb:

- Do not `await` across the `fakeAsync` boundary. The callback is synchronous; `Future`s created inside only complete when you `elapse`/`flush`, and they never complete outside the zone. Register expectations with `expectLater`/`expect(..., throwsA(...))` *inside* the callback, then elapse.
- Do not use `fakeAsync` to make real I/O fast. A socket, HTTP client, or file read does not respond to fake time; fake the boundary instead.
- Do not wrap `testWidgets` bodies in `fakeAsync`. `WidgetTester` already runs in a fake-async zone; use `await tester.pump(duration)` and `tester.pumpAndSettle()` to advance it.
- Prefer `package:clock` + `fakeAsync` over a hand-rolled `Clock` interface when the time-reading code is orchestration; keep passing plain `DateTime` values into domain logic as in §6.
