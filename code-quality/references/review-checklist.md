# Review checklist

Each item is a question to ask of the diff. Flag one only when you can name the consequence. Tags are listed in [sources.md](sources.md). Deeper material: [failure-modes.md](failure-modes.md), [security.md](security.md), [testing.md](testing.md), [smells.md](smells.md).

## 1. The change as a whole

- **Necessary?** Does something in the codebase already do this: a helper, client, type, constant or library? Code is a liability, and a near-duplicate is worse than none. [SEAG 9; PP 2]
- **One thing?** If features, refactors, reformatting and fixes are mixed together, they belong in separate commits or PRs, so a reviewer can tell mechanical lines from behaviour changes. A bug fix contains the fix plus its test. [REF 5; WELC 23; SEAG 9]
- **Reviewable size?** Far past a few hundred changed lines, or spanning unrelated areas: ask to split it, or to stack the changes. [SEAG 9]
- **Description:** does it match the current diff? Does it say what changed and why, including bundled fixes and any removed behaviour? [SEAG 9]
- **Removed behaviour:** is the reason it was added gone, and have the consumers been checked? [SEAG 15; Hyrum's Law, SEAG 1]
- **Missing partners:** files that usually change together with these but are absent from the diff, such as a registry, mapping, schema, sibling implementation, docs or fixture. `scripts/triage.sh` lists them. [CS 7, 8]
- **Better or worse?** Does the change leave the touched code better, or add a special case on top of a mess? [CC2 24; APOSD 3]

## 2. Logic and edge cases

- **Boundaries:** empty, one element, exactly full, one past full, zero, negative, maximum, first and last. Watch `<` against `<=`, and `length-1`. [TPOP 6; CC2 12, 22]
- **null vs undefined vs empty vs zero:** each needs a defined meaning and path. Absence is often better modelled as an empty value. [APOSD 10]
- **Every if has a considered else, and every switch a default that reports the unexpected** instead of silently continuing. [CC2 15; PP 4]
- **Return value on every path;** no fall-through returning garbage. [CC2 7]
- **Numbers:** no `==` on floats; money in integer minor units or a decimal type, never float; integer division and overflow; divide-by-zero guarded. [CC2 12]
- **Time:** time zones, DST, the UTC day boundary, leap days. Durations use a monotonic clock. Don't order events across machines by wall-clock time. [DDIA 8]
- **Ordering:** no dependence on unspecified map, set or iteration order, sort stability or query order. Where order matters, sort explicitly. [SEAG 1; TPOP 8]
- **Side effects inside expressions or conditions,** and dependence on evaluation order. [TPOP 1; CC2 19]
- **Existing data:** do rows, documents or saved configs created before this change still work? Tighter validation breaks saved records. Is a backfill needed? [DDIA 4; RI 13]
- **The real caller:** does the request shape the client actually sends reach this path? Are the vendor's field formats what the code assumes?

## 3. Concurrency, data integrity, failure

These are the highest-yield items. Details and fixes are in [failure-modes.md](failure-modes.md).

- **Read-modify-write** of shared data in app code, with no atomic statement, lock or version check, causes lost updates. [DDIA 7]
- **Check-then-act** (`exists` or `count`, then insert or update) is a race. Back uniqueness and "only one" rules with a constraint. [DDIA 7, 9]
- **State transitions** should be a conditional update (`WHERE status = :expected`) with the affected-row count checked. [DDIA 7]
- **Multi-step writes** need a transaction, with validation before the first write. [DDIA 7]
- **External side effects** (email, payment, webhook, publish) must not sit inside a transaction that can roll back or retry. Claim the row first, or use an outbox. [DDIA 7, 11]
- **Retries and redelivery** need idempotency (a key, an upsert, a dedupe). Retry only transient errors, with a cap and backoff with jitter. [DDIA 7, 11; RI 4]
- **Timeouts** on every network, DB or SDK call, lock and pool checkout. A timeout means the outcome is unknown, not that the call failed. [DDIA 8; RI 5]
- **Unbounded work:** queries without a limit, unbounded queues or `Promise.all` over unbounded input, and caches with no size cap. [RI 4, 5]
- **Dual writes** (DB plus cache, index or queue) from request code. [DDIA 11]
- **Deploys:** a crash halfway leaves what behind, and who cleans it up? Can it get stuck forever? Does it work while old and new versions run side by side? [DDIA 4; RI 13]

## 4. Security

Sources and sinks, plus the full rules, are in [security.md](security.md).

- Every object id from the client is checked for ownership or tenant. Queries are scoped to the caller. [OWASP A4]
- Every new entry point (route, resolver, consumer, job, CLI) has authn and authz and is deny-by-default. [OWASP A7]
- No untrusted data is concatenated into SQL, shell, eval, templates, paths, redirects, headers or HTML. [OWASP A1, A3, A10]
- Request bodies are bound to an explicit allowlist DTO, never spread onto models (mass assignment). [OWASP "Data Binding"]
- No secrets in code or config. No PII, tokens or passwords in logs, URLs or error responses. [OWASP]
- Endpoints that are expensive, unauthenticated or send email/SMS are throttled. A GET never changes state. [OWASP; CSRF]

## 5. Errors and robustness

- **No swallowed errors:** no empty catch, no catch-all that logs and carries on, no `.catch(() => undefined)` without a stated reason. Silent failures need alerting or error tracking. [CC2 8; RI 3; PP 4]
- **Fail closed:** an exception in an auth, validation or permission path must deny. [OWASP "Failing Securely"]
- **Crash early on the impossible,** near the cause, instead of continuing with bad state. [PP 4]
- **Errors at the caller's level of abstraction:** no SQL errors leaking out of a domain method; carry context. [CC2 8]
- **Detect low, handle high:** libraries return errors and don't exit, print or show UI. [TPOP 4]
- **Expected outcomes aren't exceptions;** "not found" is often a normal return. [PP 4; TPOP 4]
- **Define errors out of existence:** an operation whose end state already holds, such as deleting a missing item, shouldn't throw. [APOSD 10]
- **One error-handling policy per layer;** neighbouring code shouldn't mix null, throw and log-and-continue. [CC2 8]
- **Resources released on every path,** including exceptions (finally, using or scoped helpers). Whoever acquires a resource releases it. [PP 4; TPOP 4; RI 4]
- **User-facing messages** are generic with a correlation id; detail goes to the logs. [CC2 8; OWASP]
- **Log levels:** ERROR means an operator should act. Expected rejections are not errors. [RI 8]

## 6. Design and structure

Full catalogues: [smells.md](smells.md).

- **Shallow module or pass-through method:** an interface about as complex as its body, or a method that only forwards. [APOSD 4, 7]
- **Information leakage:** the same format, rule or constant known in two places. Temporal decomposition, i.e. split by execution order instead of by knowledge. [APOSD 5]
- **Special-purpose code inside a general mechanism,** or a lower layer named after one caller's feature. [APOSD 6, 9]
- **Complexity pushed to callers:** a new config knob the module could compute, an error callers can't act on, the same fix-up repeated around every call. [APOSD 8]
- **Overexposure:** the common case needs knowledge of rare options. Missing sensible defaults. [APOSD 5]
- **Divergent change** (one unit edited for unrelated reasons) or **shotgun surgery** (one change edits many units). [REF 3]
- **Feature envy and data classes:** behaviour far from the data it uses. [REF 3]
- **Data clumps and primitive obsession:** money, ids, ranges and statuses as bare primitives, or the same 3-4 values travelling together. [REF 3; CC2 12]
- **Repeated switch on a type or status:** use polymorphism or a lookup table. [REF 3; CC2 18]
- **Speculative generality:** unused parameters, hooks, single-implementation interfaces, code only tests call. [REF 3; UT 8]
- **Law of Demeter:** `a.b().c().d()` chains. [PP 5; REF 3]
- **Globals, hidden state between calls, objects valid only after a second init call,** or "A must be called before B". [PP 5; TPOP 4; CC2 14]
- **Layers mixed:** UI strings in domain code, SQL in presentation, lower layers calling up. [CC2 5]
- **Vendor choices scattered through business code** instead of sitting behind one adapter. Raw SDK clients exposed. [PP 2; WELC 14]
- **Policy values hard-coded** where config with defaults belongs, or config where a computed value would do. [PP 5; APOSD 8]
- **New public surface** (exports, fields, endpoints) that isn't needed. Everything exposed gets depended on. [SEAG 1]
- **Consistency:** a second way of doing something the codebase already does one way. [APOSD 17; SEAG 8]

## 7. Routines and control flow

- **One job, and a name that covers everything it does.** "And", "Process" or "Handle" in a name, or a hidden side effect, means split or rename. [CC2 7]
- **Query vs modifier:** a function that returns a value shouldn't also change observable state. [REF 10; CC2 7]
- **Parameters:** about 7 is the ceiling (fewer is better). Boolean flag parameters and bare `true`/`null` at call sites call for an options object or separate functions. Every parameter is used, and inputs aren't reassigned. [CC2 7; SEAG 8]
- **Nominal path obvious:** normal case first, guard clauses for special cases, nothing buried in an `else` of a negated test. [CC2 15; REF 9]
- **Nesting:** past 3 levels, extract, use guard clauses or use a table. [CC2 16, 19]
- **Decision points:** count 1, plus 1 per if, while, for, and, or and case. 6-10 means consider simplifying; past 10, split (a long flat switch is the exception). [CC2 19]
- **Boolean expressions:** positive form, fully parenthesised when operators mix, complex ones named (`isEligible`). [CC2 19; TPOP 1]
- **Loops:** one job per loop, a visible termination condition, the index not modified in the body or used after the loop, clear index names in nested loops. [CC2 16]
- **Recursion:** a base case and a bounded depth on user-controlled input. [CC2 17]
- **Long input-to-output mapping ladders** should be lookup tables. [CC2 18]

## 8. Data and names

- **Precise names:** not `data`, `result`, `info`, `tmp`, `flag`, `manager`, `util`, `handler2`, `raw` or `entity`. The name says what it is or what comes back. [APOSD 14; CC2 11; CS 5]
- **Booleans read as predicates** (`isReady`, not `status` or `notDone`). No double negatives. [CC2 11]
- **One name per concept,** across code, API, DB and UI copy. Never one name for two things. [APOSD 14; PP 7]
- **Name length grows with scope;** short names only in tiny scopes. [TPOP 1; CC2 11]
- **One purpose per variable:** no `-1` meaning error, no reused temporaries. [CC2 10]
- **Minimal scope and live time:** declare at first use and initialise at declaration. [CC2 10]
- **Magic numbers and strings** become named constants derived from base values, with the source of the value in a why-comment. [TPOP 1; CC2 12]
- **Enums instead of free strings, integer codes or boolean pairs** that encode several states. [CC2 12]
- **Named types instead of tuples or pairs** across function boundaries. [APOSD 18]
- **A name that no longer fits** after a behaviour change gets renamed. [REF 1]

## 9. Comments and docs

- Comments that restate the code, narrate steps, or act as section dividers get deleted. [APOSD 13; CC2 32]
- Comments the change made wrong get updated. Unrelated why-comments must not be deleted. [APOSD 16]
- Public or shared APIs document behaviour, units, bounds, the meaning of null, ownership and errors, without implementation detail. [APOSD 13; SEAG 10]
- Workarounds, magic values and deliberate oddities say why (subject to repo rules on comments). [APOSD 13; CC2 32]
- README and API docs are updated in the same change when behaviour changes. [SEAG 10]
- No unresolved `TODO` or "fix before release" without a ticket. [CC2 32]

## 10. Tests

Full rules are in [testing.md](testing.md).

- New logic has tests for the happy path and each failure path. Bug fixes have a test that fails without the fix. [SEAG 11; TDD]
- Tests assert observable behaviour, not internals. Mocks only on unmanaged out-of-process dependencies, and no asserting on stubs. [UT 5]
- Existing assertions changed in a "refactor" mean either a hidden behaviour change or brittle tests. [SEAG 12]
- No logic in tests, no skipped or `.only` tests, no sleeps, no wall-clock time, no order dependence. [UT 3, 11; SEAG 11]
- Every test can fail. Expected values are literals, not recomputed with production code. [UT 11; PP 8]

## 11. Performance

- Optimisations come with a measurement. Without one, prefer the simpler code. [TPOP 7; REF 2]
- No I/O, queries or remote calls inside loops (N+1). Collapse them into one query or a batch. [APOSD 20; CC2 25]
- No quadratic behaviour on growing data: membership checks in nested loops, O(n) calls in a loop condition. [TPOP 2; PP 6]
- Hot queries have an index, and the predicate doesn't wrap the column in a function that defeats it.
- Cache keys include everything that changes the output. Caches are bounded and refill without a stampede. [RI 4, 5]
- Shared state is read once per run, not once per item. Buffers you already hold aren't downloaded again.

## 12. Compatibility, dependencies, release

- **API and messages are additive:** no new required fields, no tightened validation on existing fields, no removed or renamed response fields. Otherwise version them. [RI 14; DDIA 4]
- **Schema changes are expand, then contract;** never drop or rename what the previous release still reads. [RI 13; DDIA 4]
- **Old code mustn't drop unknown fields** on a read-modify-write of a whole record. [DDIA 4]
- **Observable behaviour changes** (ordering, formats, error text, defaults, timing) get a consumer check. [SEAG 1]
- **Deprecation** has an owner, a replacement and a removal plan, and removal is complete (flags, config, docs, tests, fields). No new uses of deprecated things. [SEAG 15]
- **A new dependency** answers: maintained? tested? compatibility promise? could we do it simply ourselves? Is it a duplicate of an existing one? Is it free of known CVEs? It must be locked. [SEAG 21; OWASP A9]
- **Risky behaviour sits behind a flag** with a rollout and cleanup plan. [SEAG 24]
- **Config changes are reviewed like code.** Every new setting is documented with a safe default. Production never silently falls back to a no-op. [SEAG 14; RI 8]

## 13. Hygiene

- No dead code, unused imports, exports, parameters or fields, commented-out code, debug prints, or leftovers from earlier iterations. [WELC 16; APOSD 16]
- Formatting changes go in their own commit. Leave formatting nits to the formatter. [CC2 31; SEAG 8]
- Generated code or scaffolding is understood, and what isn't needed is deleted. [PP 6]
