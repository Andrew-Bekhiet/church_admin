# Test-double and boundary examples

Use doubles according to their role in the system. A stub supplies input. A mock or spy records an outgoing command that is itself part of the external contract.

## 1. Do not mock every in-process collaborator

Production:

```dart
class Price {
  const Price(this.cents);
  final int cents;
}

class TaxPolicy {
  int taxFor(Price price) => (price.cents * 0.1).round();
}

class Checkout {
  Checkout(this.taxPolicy);
  final TaxPolicy taxPolicy;

  int total(Price price) => price.cents + taxPolicy.taxFor(price);
}
```

### Bad — interaction test for an internal calculation

```dart
// Pseudocode for any mocking library.
test('checkout asks tax policy for tax', () {
  final tax = mockTaxPolicy(returning: 100);
  final checkout = Checkout(tax);

  checkout.total(const Price(1000));

  verifyTaxWasRequested(tax, const Price(1000));
});
```

Changing how `Checkout` and `TaxPolicy` divide work breaks the test even when the total stays correct.

### Good — use the real collaborator and assert the result

```dart
test('checkout includes tax in the payable total', () {
  final checkout = Checkout(TaxPolicy());

  final total = checkout.total(const Price(1000));

  expect(total, 1100);
});
```

---

## 2. Never verify a stub query

Production:

```dart
abstract interface class ExchangeRates {
  double usdPerEur();
}

class InvoiceConverter {
  InvoiceConverter(this.rates);
  final ExchangeRates rates;

  double eurToUsd(double euros) => euros * rates.usdPerEur();
}
```

A rate provider is a query dependency in this test: it supplies input.

### Bad — asserting the intermediate lookup

```dart
test('converts EUR to USD', () {
  final rates = StubRates(usdPerEur: 1.2);
  final converter = InvoiceConverter(rates);

  final dollars = converter.eurToUsd(50);

  expect(dollars, 60);
  expect(rates.readCount, 1); // implementation detail
});
```

### Good — stub the input, assert the outcome

```dart
test('fifty euros converts using the current exchange rate', () {
  final rates = StubRates(usdPerEur: 1.2);
  final converter = InvoiceConverter(rates);

  final dollars = converter.eurToUsd(50);

  expect(dollars, closeTo(60, 0.0001));
});

class StubRates implements ExchangeRates {
  StubRates({required double usdPerEur}) : _usdPerEur = usdPerEur;

  final double _usdPerEur;
  int readCount = 0;

  @override
  double usdPerEur() {
    readCount++;
    return _usdPerEur;
  }
}
```

---

## 3. Spy on an unmanaged system edge

Suppose publishing `OrderPlaced` is a contract consumed by another system. The message shape and count are externally observable.

Production boundary:

```dart
abstract interface class EventPublisher {
  Future<void> publish(String topic, Map<String, Object?> payload);
}

class OrderController {
  OrderController(this.publisher);
  final EventPublisher publisher;

  Future<void> place(Order order) async {
    // Domain work omitted.
    await publisher.publish('order.placed', {
      'orderId': order.id,
      'totalCents': order.totalCents,
    });
  }
}
```

### Good — a hand-written spy captures the external contract

```dart
class PublishedEvent {
  PublishedEvent(this.topic, this.payload);
  final String topic;
  final Map<String, Object?> payload;
}

class PublisherSpy implements EventPublisher {
  final events = <PublishedEvent>[];

  @override
  Future<void> publish(String topic, Map<String, Object?> payload) async {
    events.add(PublishedEvent(topic, Map.of(payload)));
  }
}

test('placing an order publishes one order.placed event', () async {
  final publisher = PublisherSpy();
  final controller = OrderController(publisher);
  final order = Order(id: 'o-42', totalCents: 2500);

  await controller.place(order);

  expect(publisher.events, hasLength(1));
  expect(publisher.events.single.topic, 'order.placed');
  expect(publisher.events.single.payload, {
    'orderId': 'o-42',
    'totalCents': 2500,
  });
});
```

The assertion is justified because another system can observe the message.

---

## 4. Do not assert internal event plumbing

### Bad

```dart
test('placing order calls dispatcher then serializer then transport', () async {
  // Three mocks and verifyInOrder(...)
});
```

This freezes the internal call graph.

### Good

Assert either:

- the final domain/persisted state, or
- the message that actually crosses the application boundary.

The dispatcher, serializer, and transport adapter may be reorganized freely if the external contract remains intact.

---

## 5. Managed database: assert state, not repository calls

### Bad — controller unit test mocks the private application database

```dart
test('renaming a customer saves the customer', () async {
  final repository = MockCustomerRepository();
  final controller = CustomerController(repository);

  await controller.rename('42', 'Ada');

  verify(() => repository.save(any())).called(1);
});
```

For a private application database, `save()` is an implementation detail. This test can stay green while the actual mapping/query/transaction is broken.

### Good

Use a database integration test and assert the independently reloaded customer state. See `INTEGRATION.md`.

---

## 6. Wrap third-party SDKs; mock your boundary

### Bad — tests know a vendor SDK's request object and call sequence

```dart
// Pseudocode.
verify(() => stripe.paymentIntents.create(
  PaymentIntentCreateParams(amount: 2500, currency: 'usd'),
)).called(1);
```

A vendor upgrade can break tests even if your application's payment contract did not change.

### Good — own a narrow adapter contract

```dart
abstract interface class PaymentGateway {
  Future<ChargeId> charge({required int cents, required String currency});
}
```

Test application orchestration against `PaymentGateway`; separately integration-test the adapter against the vendor's supported test environment when worthwhile.

---

## 7. Mocktail variant — only when the project already uses Mocktail

```dart
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

class MockPaymentGateway extends Mock implements PaymentGateway {}

test('capturing payment charges the externally requested amount once', () async {
  final gateway = MockPaymentGateway();
  when(
    () => gateway.charge(cents: 2500, currency: 'USD'),
  ).thenAnswer((_) async => ChargeId('ch_1'));
  final controller = PaymentController(gateway);

  await controller.capture(cents: 2500, currency: 'USD');

  verify(
    () => gateway.charge(cents: 2500, currency: 'USD'),
  ).called(1);
});
```

This is appropriate only if `PaymentGateway.charge` represents an externally observable command at the application edge. The same syntax is inappropriate for verifying a query stub or an internal collaborator.

---

## 8. Absence can be part of the contract

If blocked orders must never reach the payment provider, zero calls are externally meaningful.

```dart
test('a blocked order is not sent to the payment gateway', () async {
  final gateway = PaymentGatewaySpy();
  final controller = PaymentController(gateway);
  final order = Order.blocked(id: 'o-9', totalCents: 2500);

  final result = await controller.capture(order);

  expect(result, CaptureResult.blocked);
  expect(gateway.charges, isEmpty);
});
```

Do not generalize `zero interactions` into a rule for every internal collaborator; apply it only to an observable edge.
