# Testing

Sources: Khorikov's *Unit Testing* (UT), Beck's *TDD*, Feathers' *Working Effectively with Legacy Code* (WELC), *Software Engineering at Google* chapters 11-14 (SEAG), and the testing chapters of Code Complete (CC2) and The Practice of Programming (TPOP).

## 1. What to test, and how

Classify the changed code on two axes: how much logic or domain significance it has, and how many collaborators it touches. [UT 7]

| Code type | Logic | Collaborators | Test with |
|---|---|---|---|
| Domain logic, algorithms | high | few | **Unit tests**: output- or state-based, no mocks, thorough edge cases. Best return. |
| Trivial (getters, pass-through, plain mapping) | low | few | **No test.** |
| Controllers / orchestration | low | many | **A few integration tests**: the happy path plus the failure cases unit tests can't reach. |
| Overcomplicated (logic tangled with I/O) | high | many | **Refactor first.** Extract the decisions into a pure function or domain class and unit-test that; integration-test the thin shell (humble object, functional core). |

How to treat each kind of dependency [UT 8, 9; SEAG 13]:

1. **In-process** (your own classes): use the real thing. Never mock.
2. **Managed out-of-process** (your own DB, cache or file store, reachable only through your app): use the real instance in integration tests, run the real migrations on the same engine as production, assert end state, and don't assert on calls.
3. **Unmanaged out-of-process** (message bus, SMTP, third-party APIs, payments, outbound webhooks): mock your adapter at the edge, and assert exact call counts plus "never called" on failure paths.
4. **Mixed** (a DB shared with another system): treat the shared part as unmanaged.
5. **Logs:** test support or audit logs that are a requirement through a logger adapter. Don't test diagnostic logs.

Order of preference for test doubles: real > fake (maintained and itself tested) > stub > mock. [SEAG 13]

**Procedure:**
1. Extract the decision logic you added and unit-test it.
2. Write one integration test through the real DB for the happy path.
3. Add tests for the failure paths only an integration test reaches: constraint violation, rollback, concurrency.
4. If a test needs more than a couple of doubles to test logic, go back to step 1.
5. Skip trivial code.

## 2. Designing test cases

- **Boundaries:** just below, on, and just above each limit. Empty, one, full, full+1. First and last. [CC2 22; TPOP 6]
- **Bad data:** none, too much, the wrong kind, the wrong size, uninitialised. **Good data:** nominal, the minimum and maximum normal configurations, compatibility with old data. [CC2 22]
- **Branch coverage by basis count:** the minimum number of cases is 1 + each `if`, `while`, `for`, `and`, `or` and `case`. Every predicate should be both true and false somewhere. [CC2 22]
- **Equivalence classes:** one case per class. **Error guessing:** add cases for the team's known failure patterns. [CC2 22]
- **Properties beat examples** for complex code: round trip (encode/decode), conservation (counts and sums), comparison against a simple reference implementation. [TPOP 6]
- **State coverage over line coverage:** where can a + b be 0? [PP 8]
- **Failure paths:** inject errors, timeouts, malformed replies and resource exhaustion (a crash-test-dummy double). [TDD; SEAG 11; RI 5]
- **Easy-to-check values** (20,000, not 90,783.82), and minimal data that makes the relationship evident. [CC2 22; TDD]
- **Real and synthetic data:** leap days, huge records, foreign formats, presorted input. [PP 8]

## 3. Review rules for test code

### What a test asserts
- ⭐ **Assert observable behaviour:** the return value, persisted state, or an outgoing message to an unmanaged system. Not private helpers, call order of in-process collaborators, internal fields or generated SQL. [UT 5]
- ⭐ **The refactor question:** would a behaviour-preserving refactor break this test? If yes, it's coupled to the implementation. [UT 4]
- ⭐ **Never assert interactions on stubs** (`findById` mocks, config readers). Only commands sent to unmanaged dependencies are asserted. [UT 5; SEAG 13]
- **Assert presence and absence:** `toHaveBeenCalledTimes(1)` plus "never called" on the failure path. Give mocks distinct return values so mix-ups show. [UT 9]
- **Expected values are literals,** derived from the spec. Don't recompute them with production helpers or constants, or the test is a tautology. [UT 11; SEAG 12]
- **Every test must be able to fail.** Break the code, or write the test first and watch it go red. [TDD; PP 8; REF 4]
- **Clear failure output:** assertions that show expected against actual, not `assertTrue(list.contains(x))`. [SEAG 12]

### Mocks and doubles
- ⭐ **Mock only unmanaged out-of-process dependencies,** at the very edge, through types you own. Wrap third-party SDKs in an adapter and mock the adapter. [UT 8, 9]
- **No mocks in domain unit tests.** No partial mocks or `spyOn(sut, 'ownMethod')`. [UT 9, 11]
- **Single-implementation interfaces created only so something can be mocked** are a smell. [UT 8]
- **Walls of stubs** that mirror the implementation are a smell: use real objects or a fake. [SEAG 13]
- **A fake must behave like the real thing.** Run the same contract tests against both. [TDD; SEAG 13]
- **Boundaries covered only by mocks** also need an integration or contract test. [SEAG 14]

### Structure and readability
- ⭐ **One act per unit test** (arrange, act, assert). An act section longer than one line means the API leaks an invariant. [UT 3]
- **No `if`, loops, try/catch or computed expectations in tests.** Use straight-line tests, or a parameterized test when only the data differs. [UT 3; SEAG 12]
- ⭐ **Name tests after the behaviour,** in domain language (`delivery_with_past_date_is_invalid`), not `test_methodName` or "should work". [UT 3; SEAG 12]
- **DAMP over DRY:** the values an assertion depends on are visible in the test body. Share data *construction* through factories or builders, not assertions or giant `beforeEach` blocks. [SEAG 12; UT 3; CS 9]
- **Parameterize same-behaviour cases;** keep different behaviours in separate tests. [UT 3]

### Isolation and speed
- **Hermetic and deterministic:** no sleeps, no wall clock (inject time as a value), no unseeded randomness, no shared mutable fixtures, no order dependence. Never add retries to hide a flaky test. [UT 11; SEAG 11; TDD]
- **A test that touches the DB, network or filesystem is an integration test.** Put it in that suite. [WELC 2]
- **DB tests:** arrange, act and assert use separate connections or units of work; data is cleaned at the start of each test; tests run sequentially; no in-memory stand-in for the production engine. [UT 10]

### Anti-patterns
- ⭐ **Don't test private methods or widen visibility for tests.** If private logic is too complex to reach through the public API, extract it into its own class. [UT 11; SEAG 12]
- **No test-only branches in production code** (`if (NODE_ENV === 'test')`). Use an injected seam. [UT 11; WELC 4]
- **No tests of trivial code,** and no tests written just to raise a coverage number. Coverage is a negative indicator only: low is bad, high proves nothing. [UT 1, 7; SEAG 11]
- **No skipped, `.only` or commented-out tests in a merge.** Don't delete or loosen a failing test to get green. [TDD; SEAG 11]
- **Existing assertions edited in a refactor** mean a hidden behaviour change or a brittle test. Decide which. [SEAG 12]

### Bug fixes and legacy code
- ⭐ **A bug fix ships with a regression test at the smallest scope that reproduces the bug,** and the test fails without the fix. [TDD; SEAG 9; TPOP 6]
- ⭐ **Cover, then modify:** changing untested code needs characterization tests first. "Tested manually" doesn't count. [WELC 2, 13]
- **Characterization tests record actual behaviour.** Label suspicious values as suspicious instead of silently pinning them. [WELC 13]
- **Test the specific change:** would any test notice if the changed line broke? [WELC 13]
- **When effects fan out, test at a pinch point.** [WELC 11, 12]
- **New code in an untested class goes in a sprouted or wrapped unit that has its own tests.** [WELC 6]

## 4. Tensions

- **Classical vs London school:** this skill follows classical (UT). In a mock-heavy codebase, flag only mocks of in-process or managed collaborators; don't demand a suite rewrite.
- **Integration tests cost more,** so each must protect something a unit test can't. In CRUD-heavy apps with little domain logic, integration tests alone are legitimate. [UT 8]
- **Legacy scaffolding** (exposing a static, subclass-and-override) is fine temporarily while breaking dependencies. Flag it if it lingers after public-API tests cover the behaviour. [WELC 9, 25]
- **Test-first vs test-after:** UT cares about what a test verifies, not when it was written. With test-after, prove the test can fail.
- **Interaction tests are right** for state-changing side effects (sent once, written once) and for call-count limits such as caching. [SEAG 13]
