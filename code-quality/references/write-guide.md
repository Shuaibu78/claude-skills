# Write guide

Principles for writing and changing code. Apply them while you write, then check the diff with [review-checklist.md](review-checklist.md).

## 1. Changing code safely

**Decide the kind of change first:** feature, bug fix, refactor or optimisation. Do one kind per commit. While adding a feature, don't restructure; while refactoring, don't change behaviour. If the existing design makes the feature awkward, refactor first with tests green, then add the feature. [WELC 1; REF 2, 5]

### A. Code with tests, or new code: the test-first cycle [TDD; UT]

1. Write a test list: operations, null and empty cases, foreseeable refactors. Park new ideas on the list instead of acting on them.
2. Pick the next test that teaches you something and that you can pass. For a new unit, start with a trivial starter case.
3. Write the assertion first, then the setup. Use minimal, evident data and a behaviour-scenario name.
4. **Red:** run the test and watch it fail for the expected reason.
5. **Green** in the smallest step:
   - fake it (return a constant);
   - triangulate, if you're unsure of the abstraction;
   - write the obvious implementation, if it's trivial.

   If something surprises you, take smaller steps.
6. **Refactor:** remove duplication within the code and between test and code. Add no behaviour, and run the tests after each step.
7. Check the test against [testing.md](testing.md): observable behaviour, the right doubles, one act.
8. Before merging: the whole suite is green, nothing is skipped, and a regression test exists for each bug found.

### B. Code without tests: the legacy change algorithm [WELC 2, 13, 23]

1. **Find the change points.** If you don't understand the code, do a scratch refactor on a throwaway branch to learn it, then delete it.
2. **Find the test points.** Reason about what your edit can affect. Prefer a pinch point where one test senses many changes.
3. **Break dependencies** only as far as needed to get tests in. Use object seams: a constructor or parameter injection, or subclass-and-override. Keep these first edits mechanical: preserve signatures, lean on the compiler, do one thing per edit, and no cleanup yet.
4. **Write characterization tests:**
   1. Assert something you know is wrong.
   2. Read the actual value from the failure.
   3. Record it as the expected value.

   Target the exact lines you'll change. Label suspicious values instead of blessing them.
5. **Make the change.** Put new behaviour in a *sprouted* method or class, or *wrap* the old method, and develop that part test-first. Keep edits to the old code small.
6. Leave a bigger island of tested code than you found. If tests can't be added in reasonable time, say so and take the least invasive route.

### C. Refactoring [REF 1, 2, 4; CC2 24]

- Make sure tests exist first. Refactor in small steps and run the tests after each one.
- Refactor when it makes the next change easier, when you're fixing a bug, or when you've just understood confusing code. Don't schedule it as a separate phase.
- Don't refactor code that doesn't work: rewrite it, deciding component by component. Very close to a deadline, record it as debt with a ticket.
- **Published interfaces:** add the new one and have the old one delegate to it (never copy the body). Deprecate the old one with a removal plan.
- A large refactor goes through a shim or adapter in independently verifiable slices, not one giant change. [SEAG 22]

### D. Debugging [CC2 23; TPOP 5; PP 3]

1. Stabilise the failure: reproduce it and shrink it to the smallest failing case.
2. Form a hypothesis that accounts for *all* the data. Test it, and refine it rather than discarding evidence that doesn't fit.
3. Narrow it down by bisecting the input, the code, or the history (`git bisect`; check recent changes first).
4. Fix the cause, not the symptom. A `if (id == 45) total += 3.45` style patch is never a fix.
5. Add a test that failed before the fix, then look for the same mistake elsewhere: grep for the pattern and check the copies.
6. Assume the bug is in your code before blaming the library or compiler. Change one thing at a time.

## 2. Design

- **Deep modules:** a simple interface hiding substantial functionality. A module's cost is its interface; its benefit is what it hides. [APOSD 4]
- **Information hiding:** each module owns a few decisions (a format, protocol, data structure, algorithm or vendor) that appear nowhere else. Split by knowledge, not by execution order. Don't expose internal collections or pair every field with a getter and setter. [APOSD 5; CC2 5, 6]
- **Make the common case simple:** sensible defaults, and the module does the right thing unasked. Keep rare options separate. [APOSD 4, 5]
- **Somewhat general-purpose:** the interface is general enough for several uses, and the functionality covers only today's needs. Lower layers carry no caller-specific names. Push special-purpose code up toward callers. [APOSD 6, 9]
- **Pull complexity down:** handle the hard case inside the module instead of adding a config knob or throwing at every caller. Before adding a knob, ask whether callers can really pick a better value than the module can. [APOSD 8]
- **Each layer offers a different abstraction.** No pass-through methods or pass-through variables threaded through layers that don't use them. A small, immutable context object is the least bad fix for the latter. [APOSD 7]
- **Together or apart:** combine code that shares information, is always used together, or can't be understood alone; separate what's truly independent. Don't split just because something is long. [APOSD 9]
- **Design it twice:** for a new module or API, sketch two genuinely different interfaces and compare them. [APOSD 11; CC2 5]
- **Comment-first:** write the interface comment before the body. If it's hard to write, the design is wrong. [APOSD 15]
- **DRY applies to knowledge:** every fact (rule, limit, format, schema) has one authoritative source, and the rest is derived or generated. If you must duplicate for performance (a cache), hide the copy behind its owner. [PP 2]
- **Orthogonality:** a change to one requirement should touch one module. Keep vendor and framework details behind a small adapter. No global mutable state, and treat singletons as globals. [PP 2, 5]
- **Avoid temporal coupling:** objects are valid after construction, there's no "call A before B" without the types enforcing it, and the design holds up under concurrency. [PP 5]
- **Contracts:** state preconditions, postconditions and invariants. Be strict in what you accept and promise as little as possible. A subtype may accept more and promise more, never less. [PP 4]
- **Model with types:** discriminated unions for variants, enums for states, value objects for money, ids and ranges, named records instead of tuples. [REF 3; CC2 12; APOSD 18]
- **Composition over implementation inheritance.** Inherit only for "is a" relationships, keep hierarchies shallow, and keep base-class state private. [CC2 6; APOSD 19]
- **Separate the model from views and transport.** Keep business logic out of UI and controllers, and keep controllers thin. [PP 5; UT 7]
- **Configuration holds details; code holds abstractions:** limits, thresholds, URLs and policies go in config with safe defaults and are read through the project's config layer. [PP 5]

## 3. Construction

### Routines [CC2 7, 14]
- One job done completely, with a name that covers everything it does. Use verb + object for procedures and name functions for what they return.
- Separate queries from modifiers.
- Few parameters, ordered input → modify → output, and consistent across sibling functions. Group them into an object only if the group is a real concept.
- Make order dependencies explicit: pass the result of step A into step B.
- Keep related statements together, and declare variables at first use.

### Control flow [CC2 15-19; REF 9]
- The nominal path reads top to bottom. Handle special cases with guard clauses at the top.
- Nesting stays at 3 levels or fewer. Write boolean expressions positively and name the complex ones.
- Every switch has a default that reports the unexpected.
- A loop does one job, has an obvious exit, and doesn't modify its index.
- Recursion has a base case and bounded depth.
- Use a lookup table for many-way mappings on data.

### Variables and names [CC2 10-12; APOSD 14; TPOP 1]
- Minimise scope and live time, initialise at declaration, and give each variable one purpose.
- Names are precise, domain-level, and as long as their scope needs. One name per concept, everywhere.
- Booleans are predicates. No double negatives.
- Named constants derived from base values (only 0 and 1 may appear bare), with a why-comment saying where each value comes from.
- Money in integer minor units or a decimal type. No float equality. Make conversions explicit.

### Errors and defensive programming [CC2 8; PP 4; TPOP 4; APOSD 10]
- Validate at trust boundaries (barricades) and trust data inside them.
- Use assertions for "can't happen" and error handling for "might happen". Assertions have no side effects.
- Check every error return. No empty catch blocks. Catch only what you can handle.
- Crash early, near the cause, on impossible state.
- Define errors out of existence where the end state already holds; keep the errors callers truly need.
- Throw at the caller's level of abstraction, with context.
- Pick one error policy per layer and follow the project's.
- Whoever acquires a resource releases it, in the same scope, on every path (finally, using, with).

### Comments [APOSD 12-13; CC2 32]
- Interface comments: behaviour, arguments, return, errors, side effects, units, the meaning of null, ownership.
- Implementation comments: why, not what. Cover workarounds, the source of a magic value, and deliberate oddities.
- Update comments in the same change. Never narrate.
- Subject to the repo's and the user's rules on comments.

## 4. Correctness under failure

Apply [failure-modes.md](failure-modes.md) to every write, external call, job and consumer. The non-negotiables:
- atomic conditional updates or constraints instead of check-then-act;
- idempotent retries of transient errors only;
- timeouts on everything;
- bounded queries and queues;
- no external side effects inside a transaction that can roll back;
- additive schema and API changes, expand then contract.

## 5. Performance [TPOP 7; CC2 25-26; APOSD 20; REF 2]

- Start simple and correct. Choose the equally simple faster option when one exists: a hash instead of a linear scan, one query instead of N.
- Know the costs: network, then disk, then allocation, then arithmetic. Never do I/O per item in a loop.
- Estimate the algorithm's order for the data size it will see in production. Avoid quadratic work on data that grows.
- Optimise only with a measurement: profile, change one thing, re-measure, revert what didn't help.
- Design hot paths so one check moves all special cases out of the way, then straight-line code.
