# Unit-test examples

These examples use `package:test`. Adapt names/imports to the repository. The production snippets are intentionally small so the test-design contrast stays visible.

## 1. Name behavior, not implementation

### Bad — method-shaped and implementation-shaped

```dart
test('calculateDiscount_calls_percentage_calculator_and_returns_value', () {
  final calculator = DiscountCalculator();

  final result = calculator.calculateDiscount(100, 0.2);

  expect(result, 20);
});
```

The assertion is fine, but the name advertises a method and an internal calculation rather than the business rule.

### Good — client-readable behavior

```dart
test('premium customers receive twenty percent off', () {
  final pricing = PricingPolicy();
  final customer = Customer.premium();

  final total = pricing.priceFor(customer, subtotal: 100);

  expect(total, 80);
});
```

A refactor can rename helpers or replace the discount algorithm without changing the test as long as the rule remains true.

---

## 2. Prefer output-based tests

Production:

```dart
class ShippingPolicy {
  int feeFor({required int subtotal, required bool expedited}) {
    if (subtotal >= 100) return 0;
    return expedited ? 15 : 5;
  }
}
```

### Bad — reconstructing internal branches in the test

```dart
test('feeFor uses free-shipping threshold', () {
  final policy = ShippingPolicy();
  const subtotal = 120;
  final expected = subtotal >= 100 ? 0 : 5;

  final result = policy.feeFor(subtotal: subtotal, expedited: false);

  expect(result, expected);
});
```

The test duplicates domain knowledge. A bug copied into both production and test can pass.

### Good — explicit input and expected outcome

```dart
test('orders of one hundred or more ship for free', () {
  final policy = ShippingPolicy();

  final fee = policy.feeFor(subtotal: 120, expedited: false);

  expect(fee, 0);
});
```

---

## 3. One Act per unit test

### Bad — a scenario transcript with multiple Acts

```dart
test('cart lifecycle', () {
  final cart = Cart();

  cart.add(Item('book', 30));
  expect(cart.total, 30);

  cart.add(Item('pen', 5));
  expect(cart.total, 35);

  cart.remove('book');
  expect(cart.total, 5);
});
```

One failure can obscure which behavior regressed, and later steps depend on earlier steps.

### Good — one behavior per test

```dart
group('Cart', () {
  test('adding an item increases the total by its price', () {
    final cart = Cart();

    cart.add(Item('book', 30));

    expect(cart.total, 30);
  });

  test('removing an item excludes its price from the total', () {
    final cart = Cart()..add(Item('book', 30))..add(Item('pen', 5));

    cart.remove('book');

    expect(cart.total, 5);
  });
});
```

The cascade in Arrange is setup, not a second Act: it establishes the starting state before the single behavior under test.

---

## 4. Keep branching out of test bodies

### Bad — one test interprets multiple behaviors

```dart
test('shipping cases', () {
  for (final subtotal in [50, 100, 150]) {
    final fee = ShippingPolicy().feeFor(
      subtotal: subtotal,
      expedited: false,
    );

    if (subtotal >= 100) {
      expect(fee, 0);
    } else {
      expect(fee, 5);
    }
  }
});
```

### Good — data generates independent tests

```dart
final cases = <({int subtotal, int expected})>[
  (subtotal: 0, expected: 5),
  (subtotal: 99, expected: 5),
  (subtotal: 100, expected: 0),
  (subtotal: 150, expected: 0),
];

for (final c in cases) {
  test('subtotal ${c.subtotal} has shipping fee ${c.expected}', () {
    final policy = ShippingPolicy();

    final fee = policy.feeFor(subtotal: c.subtotal, expedited: false);

    expect(fee, c.expected);
  });
}
```

Each generated test still has one linear AAA flow.

---

## 5. Do not hide relevant Arrange data in shared setup

### Bad — broad `setUp` creates invisible assumptions

```dart
late Store store;
late Customer customer;

setUp(() {
  store = Store()..stock('shampoo', 10);
  customer = Customer();
});

test('purchase succeeds when stock is sufficient', () {
  final result = customer.purchase(store, sku: 'shampoo', quantity: 5);

  expect(result, isTrue);
  expect(store.quantityOf('shampoo'), 5);
});
```

The important starting inventory is outside the test. Changing shared setup can break unrelated tests.

### Good — generic helper, explicit scenario input

```dart
test('purchase succeeds when stock is sufficient', () {
  final store = storeWithStock(sku: 'shampoo', quantity: 10);
  final customer = Customer();

  final result = customer.purchase(store, sku: 'shampoo', quantity: 5);

  expect(result, isTrue);
  expect(store.quantityOf('shampoo'), 5);
});

Store storeWithStock({required String sku, required int quantity}) {
  return Store()..stock(sku, quantity);
}
```

The helper removes noise without hiding the scenario's decisive values.

---

## 6. Multiple assertions can describe one behavior

### Bad — splitting one atomic outcome into artificial tests

```dart
test('successful transfer debits source', () {
  final accounts = accountsForTransfer();
  accounts.service.transfer(from: 'A', to: 'B', amount: 25);
  expect(accounts.source.balance, 75);
});

test('successful transfer credits destination', () {
  final accounts = accountsForTransfer();
  accounts.service.transfer(from: 'A', to: 'B', amount: 25);
  expect(accounts.destination.balance, 75);
});
```

This duplicates Arrange/Act and can make one business outcome look like two unrelated behaviors.

### Good — assert the complete postcondition

```dart
test('successful transfer moves the amount between accounts', () {
  final accounts = accountsForTransfer();

  accounts.service.transfer(from: 'A', to: 'B', amount: 25);

  expect(accounts.source.balance, 75);
  expect(accounts.destination.balance, 75);
});
```

Assertion count is not the unit boundary; behavior is.

---

## 7. State assertions must be client-relevant

Production:

```dart
class Subscription {
  Subscription({required this.expiresAt});

  DateTime expiresAt;

  void renewFrom(DateTime now) {
    final base = expiresAt.isAfter(now) ? expiresAt : now;
    expiresAt = base.add(const Duration(days: 30));
  }
}
```

### Good — state is part of the contract

```dart
test('renewing an active subscription extends the current expiry', () {
  final subscription = Subscription(
    expiresAt: DateTime.utc(2030, 1, 31),
  );

  subscription.renewFrom(DateTime.utc(2030, 1, 1));

  expect(subscription.expiresAt, DateTime.utc(2030, 3, 2));
});
```

`expiresAt` matters to clients, so asserting it is not implementation coupling.

### Bad — exposing state solely so the test can inspect it

```dart
class Subscription {
  int _renewalAlgorithmStep = 0;

  // Added only for tests.
  int get renewalAlgorithmStep => _renewalAlgorithmStep;
}
```

Do not widen the production API to inspect intermediate state.

---

## 8. Test errors as observable outcomes

Production:

```dart
class WithdrawalPolicy {
  int withdraw({required int balance, required int amount}) {
    if (amount > balance) {
      throw StateError('insufficient funds');
    }
    return balance - amount;
  }
}
```

### Bad — manual exception bookkeeping

```dart
test('cannot overdraw', () {
  var threw = false;
  try {
    WithdrawalPolicy().withdraw(balance: 10, amount: 20);
  } catch (_) {
    threw = true;
  }
  expect(threw, isTrue);
});
```

### Good — semantic exception matcher

```dart
test('withdrawing more than the balance is rejected', () {
  final policy = WithdrawalPolicy();

  final act = () => policy.withdraw(balance: 10, amount: 20);

  expect(
    act,
    throwsA(
      isA<StateError>().having(
        (e) => e.message,
        'message',
        'insufficient funds',
      ),
    ),
  );
});
```

---

## 9. Await asynchronous behavior

### Bad — fire-and-forget assertion

```dart
test('loads profile', () {
  final future = service.loadProfile('42');
  future.then((profile) => expect(profile.name, 'Ada'));
});
```

The test body can finish before the callback assertion is observed correctly.

### Good — await the behavior

```dart
test('loading an existing profile returns its public data', () async {
  final service = profileServiceWithUser(id: '42', name: 'Ada');

  final profile = await service.loadProfile('42');

  expect(profile.name, 'Ada');
});
```

Or, when the Future itself is the observable:

```dart
test('loading a missing profile fails with ProfileNotFound', () async {
  final service = profileServiceWithoutUsers();

  final future = service.loadProfile('missing');

  await expectLater(future, throwsA(isA<ProfileNotFound>()));
});
```

---

## 10. Avoid testing trivial code for coverage

### Bad

```dart
test('name getter returns name', () {
  final user = User(name: 'Ada');
  expect(user.name, 'Ada');
});
```

If the constructor/getter is trivial and already exercised by meaningful tests, this adds maintenance without useful regression protection.

### Good

```dart
test('display name falls back to email when the profile name is blank', () {
  final user = User(name: '   ', email: 'ada@example.com');

  final displayName = user.displayName;

  expect(displayName, 'ada@example.com');
});
```

The second test protects a decision, not syntax.
