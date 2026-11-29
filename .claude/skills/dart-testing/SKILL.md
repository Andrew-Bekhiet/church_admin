---
name: dart-testing
description: Behavior-first Dart testing. Use when writing, reviewing, or refactoring Dart or Flutter unit/integration tests; choosing test boundaries or test doubles; diagnosing brittle, slow, or low-value tests.
---

# Dart testing

Write **behavior-first** tests: protect client-visible behavior while leaving implementation free to change. Optimize for sustainable change, not test count or coverage percentage.

This skill adapts Vladimir Khorikov's *Unit Testing: Principles, Practices, and Patterns* to Dart. Fit the repository first: use its runner, assertions, helpers, dependency strategy, and test commands instead of introducing infrastructure just to match these examples.

## Workflow

### 1. Read the repository before writing tests

Inspect only enough project/config/test files to determine:

- Dart vs Flutter, test runner, assertions, test locations, tags, and commands.
- Existing mocking libraries and conventions in nearby tests.
- Existing database/integration harnesses and reusable test helpers.

If both `mocktail` and `mockito` are already available, **prefer Mocktail for new or edited mocks** unless nearby tests or a required generated-Mockito pattern make Mockito the repository-local choice. Do not migrate unrelated Mockito tests or add Mocktail to a Mockito-only project solely for this preference.

**Done when:** the change fits the repository without avoidable test infrastructure.

### 2. Name the behavior boundary

Test one unit of **behavior**, not one class in artificial isolation. Classify the target:

- **Domain model / algorithm:** important logic; unit-test heavily.
- **Controller / orchestrator:** mostly coordination/I/O; prefer a smaller integration-test set.
- **Trivial code:** usually do not test directly.
- **Overcomplicated code:** split logic from orchestration before building a mock forest.

Use a Humble Object split when framework/I/O coupling traps important decisions: pure logic inside, thin effectful shell outside.

**Done when:** the target is a client-meaningful behavior and important logic is separable from I/O.

### 3. Assert the strongest observable

Prefer, when design permits:

1. **Output-based** — inputs → returned result.
2. **State-based** — operation → client-meaningful state.
3. **Communication-based** — outgoing interaction only when it crosses the system boundary and is externally observable.

Write black-box assertions about **what** the system promises. Use white-box knowledge only to discover scenarios. Public implementation details are still implementation details.

**Done when:** behavior-preserving changes to helpers, algorithms, call order, SQL shape, or in-process collaboration do not break the test.

### 4. Make every test earn its maintenance cost

Judge tests by Khorikov's four pillars:

- **Protection against regressions** — meaningful logic and outcomes are exercised.
- **Resistance to refactoring** — implementation details do not cause false alarms; treat this as non-negotiable.
- **Fast feedback** — use the cheapest level that provides adequate protection.
- **Maintainability** — keep tests readable and operationally simple.

Coverage is a **gap signal, never a target**. Do not add getter, constructor, wiring, or assertion-free tests to move a percentage.

**Done when:** each test protects a specific behavior, risk, invariant, error path, or external contract.

### 5. Write one readable AAA story

Use Arrange → Act → Assert with one logical Act. Keep branching out of test bodies. Multiple assertions are fine when they describe one behavior/postcondition. Prefer explicit per-test setup; extract only irrelevant ceremony. Parameterize only cases expressing the same behavior.

Name `test()` descriptions in domain language, not rigid `method_scenario_expectedResult` vocabulary. AAA comments are optional scaffolding.

See [`examples/UNIT.md`](examples/UNIT.md) for comprehensive good/bad Dart examples: naming, AAA, fixtures, parameterized cases, output/state assertions, async failures, and coverage traps.

**Done when:** the scenario and expected behavior are understandable without opening distant setup code.

### 6. Use doubles by role and boundary

A **stub** supplies input. A **mock/spy** records an outgoing interaction that is itself part of the observable contract.

- Never verify calls to stubs/query dependencies.
- Prefer real in-process collaborators over mocks.
- Do not mock every class merely to isolate the SUT.
- Mock/spy externally observable commands at system edges.
- Verify significant call counts, including zero when absence is contractual.
- Mock adapters/interfaces you own rather than third-party SDK types.
- Prefer a small hand-written spy when clearer than a mocking DSL.

For out-of-process dependencies, distinguish **managed** dependencies (private DB/files/service state: test real state) from **unmanaged** dependencies (message bus/webhook/SMTP/external command: mock or spy the outgoing contract).

See [`examples/DOUBLES.md`](examples/DOUBLES.md) for Mocktail guidance and good/bad examples involving stubs, mocks, spies, repositories, HTTP clients, message buses, and third-party APIs.

**Done when:** every verified interaction represents a real external contract rather than internal collaboration.

### 7. Put integration tests at real managed boundaries

When correctness depends on a managed database/filesystem/service, prefer a production-equivalent dependency over a behaviorally different in-memory substitute. Assert independently observed final state, not ORM/repository implementation calls.

Keep integration scenarios fewer than unit scenarios: emphasize the happy path plus behavior that only the real dependency or system edge can prove.

See [`examples/INTEGRATION.md`](examples/INTEGRATION.md) for managed/unmanaged dependencies, database setup/cleanup, independent units of work, transaction boundaries, and repository coverage.

**Done when:** the test can catch boundary/mapping/query/transaction regressions a unit test cannot.

### 8. Remove nondeterminism and test-only design damage

Make time, randomness, IDs, and similar inputs explicit at the narrowest useful boundary. Do not expose private state, add test-only production switches, mutate global clocks, partially mock concrete classes, or sleep for synchronization just to make tests pass.

When the behavior under test *is* the passage of time (debounce, retry backoff, timeouts, periodic polling, cache expiry, `Stream` timing), run the test body inside `fakeAsync` from `package:fake_async` and advance time with `async.elapse(...)` / `async.flushTimers()` instead of awaiting real delays. It is the right tool when production code uses `Timer`, `Future.delayed`, `Stream.periodic`, `.timeout`, or `clock.now()`; it is the wrong tool when the delay is incidental (await the real completion signal), when the code does real I/O (fake time cannot make sockets or files respond), or inside `testWidgets` (`WidgetTester` already runs in its own fake zone, so use `tester.pump(duration)` there). Combine with `package:clock` for `DateTime.now()`/`Stopwatch` so wall-clock reads track fake time.

See [`examples/ANTIPATTERNS.md`](examples/ANTIPATTERNS.md) for comprehensive good/bad alternatives covering private methods/state, code pollution, time, partial mocks, coverage chasing, SQL/log assertions, and async synchronization.

**Done when:** tests control inputs without shared mutable state or production APIs created only for tests.

### 9. Prove the test earns its place

Run the narrowest relevant test command, then broader repository verification when warranted. For a regression, obtain a **red** signal against the faulty behavior when feasible, then green after the fix.

Reject or rewrite tests that survive the bug, fail on behavior-preserving refactors, assert internals, verify stubs, hide essential setup, branch through multiple behaviors, rely on wall-clock sleeps, or substitute mocks for boundaries that need real integration coverage.

**Done when:** the test detects the intended broken behavior, resists refactoring, runs at the appropriate level, and remains readable.

## Example index

Load only the branch needed for the task:

- [`examples/UNIT.md`](examples/UNIT.md) — unit-test structure, behavior assertions, fixtures, parameterization, async behavior.
- [`examples/DOUBLES.md`](examples/DOUBLES.md) — Mocktail/Mockito choice, stubs, mocks, spies, owned boundaries, system-edge verification.
- [`examples/INTEGRATION.md`](examples/INTEGRATION.md) — managed dependencies, databases, transactions, cleanup, repositories.
- [`examples/ANTIPATTERNS.md`](examples/ANTIPATTERNS.md) — private internals, code pollution, time and `fakeAsync`, partial mocks, coverage and synchronization traps.

When reviewing a suite, sample each distinct style/problem area and apply the relevant rules above; never infer suite quality from coverage percentage alone.
