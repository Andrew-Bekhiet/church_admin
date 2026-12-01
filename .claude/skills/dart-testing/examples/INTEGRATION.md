# Integration-test examples

The concrete database APIs vary across Dart packages. Treat the following harness types as placeholders for the repository's real test infrastructure; preserve the structure, not the invented names.

## 1. Managed vs unmanaged dependencies

A private application database is normally **managed**: clients cannot observe SQL calls, only resulting behavior/state. A webhook, message bus, SMTP command, or public external API command is normally **unmanaged**: another system observes the interaction.

### Bad — mock both dependencies

```dart
test('changing email updates customer and emits event', () async {
  final repo = MockCustomerRepository();
  final bus = MockEventBus();
  final controller = CustomerController(repo, bus);

  await controller.changeEmail('42', 'new@example.com');

  verify(() => repo.save(any())).called(1);
  verify(() => bus.publish(any())).called(1);
});
```

The repository call is internal and does not prove persistence works. The bus assertion is too vague to protect the external contract.

### Good — real database, spy at the external edge

```dart
test('changing email persists it and publishes the public event', () async {
  await db.clean();
  await db.insertCustomer(id: '42', email: 'old@example.com');
  final bus = EventBusSpy();
  final controller = buildController(database: db, eventBus: bus);

  await controller.changeEmail('42', 'new@example.com');

  final reloaded = await db.loadCustomerFresh('42');
  expect(reloaded.email, 'new@example.com');
  expect(bus.events, hasLength(1));
  expect(bus.events.single.topic, 'customer.email-changed');
  expect(bus.events.single.payload, {
    'customerId': '42',
    'email': 'new@example.com',
  });
});
```

The test proves both sides that matter: final state in the managed dependency and the contract sent to the unmanaged dependency.

---

## 2. Keep Arrange, Act, and Assert on independent units of work

ORM/session caches can make a test pass without proving that production persistence works.

### Bad — one session sees its own cached objects

```dart
test('rename persists', () async {
  final session = await db.openSession();
  final customer = Customer(id: '42', name: 'Old');
  await session.insert(customer);

  final controller = CustomerController(session);
  await controller.rename('42', 'Ada');

  final reloaded = await session.findCustomer('42');
  expect(reloaded.name, 'Ada');
});
```

### Good — separate setup, production operation, and verification contexts

```dart
test('renaming a customer persists the new name', () async {
  await db.clean();

  await usingSession(db, (arrange) async {
    await arrange.insert(Customer(id: '42', name: 'Old'));
  });

  await usingSession(db, (act) async {
    final controller = CustomerController(act);
    await controller.rename('42', 'Ada');
  });

  final reloaded = await usingSession(
    db,
    (assertSession) => assertSession.findCustomer('42'),
  );
  expect(reloaded.name, 'Ada');
});
```

The exact helper names should come from the project. The important property is independent units of work/connections for the three phases when caching could mask persistence defects.

---

## 3. Clean before the test

### Bad — cleanup only after success

```dart
test('creates customer', () async {
  await db.insertCustomer(id: '42', email: 'a@example.com');
  expect(await db.exists('42'), isTrue);
  await db.deleteCustomer('42');
});
```

If the test aborts before the last line, later runs inherit stale data.

### Good — establish a known starting state

```dart
test('creates customer', () async {
  await db.cleanCustomers();

  await app.createCustomer(id: '42', email: 'a@example.com');

  expect(await db.exists('42'), isTrue);
});
```

Repository infrastructure may also register best-effort teardown, but the test must not rely on the previous run having cleaned up successfully.

---

## 4. Use the production database engine when database behavior matters

### Bad

Production uses PostgreSQL, but integration tests swap it for an in-memory database solely for speed and then claim to cover SQL, migrations, constraints, and transaction behavior.

### Good

Run database integration tests against a disposable/test PostgreSQL instance configured through the repository's harness. Keep most logic in fast unit tests so the smaller database suite can afford the real dependency.

An in-memory fake can still be useful as a unit-test collaborator when the test intentionally does **not** claim to validate persistence semantics.

---

## 5. Do not duplicate repository-only tests without distinct value

### Bad

```dart
test('CustomerRepository.save calls INSERT', () async {
  // Assert exact SQL string or mocked driver call.
});
```

This is brittle and overlaps with higher-value integration scenarios.

### Good

Cover repository behavior through an application scenario that writes and reloads real data. If the repository contains a nontrivial pure mapping algorithm, extract it:

```dart
class CustomerRowMapper {
  Customer fromRow(Map<String, Object?> row) {
    // Nontrivial mapping/normalization logic.
  }
}
```

Then unit-test `CustomerRowMapper` with output-based tests and leave SQL/ORM correctness to the real-database integration suite.

---

## 6. Put most edge cases in unit tests

Suppose `changeEmail` has rules for invalid format, unchanged email, corporate-domain transitions, and suspended users.

### Bad

Create a slow database integration test for every domain branch.

### Good

- Unit-test the domain rules exhaustively with plain values/objects.
- Keep one integration happy path proving load → domain decision → save → external event wiring.
- Add integration edge cases only where the edge specifically depends on persistence, serialization, transaction, or external-boundary behavior.

---

## 7. Sequential database tests are the safe default

### Bad

Parallelize shared-database tests before establishing unique schemas/databases/transactions and deterministic cleanup; accept flakes as "CI noise."

### Good

Keep database integration tests sequential unless the repository already has a proven isolation mechanism. Parallelize the large unit-test suite instead; optimize the expensive suite only when measured runtime justifies the extra infrastructure.
