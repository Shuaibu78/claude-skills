# Sources

Citation tags are used throughout the skill. A number after a tag is a chapter number. Rules were extracted from the full text of each book and condensed. Where a rule goes beyond the book, the file says so: *(current practice)* in security.md, or the rule is listed as derived.

| Tag | Book | Contributes |
|---|---|---|
| APOSD | John Ousterhout, *A Philosophy of Software Design* | Module design (deep modules, information hiding), red flags, defining errors out of existence, interface comments, precise names |
| CC2 | Steve McConnell, *Code Complete*, 2nd ed. | Line-level construction (routines, variables, conditionals, loops, names), defensive programming, thresholds, reviews, developer testing, debugging |
| REF | Martin Fowler, *Refactoring*, 1st ed. (1999) | The bad-smells catalogue, rule of three, two hats, refactoring safely |
| PP | Hunt & Thomas, *The Pragmatic Programmer* (1999) | DRY, orthogonality, Law of Demeter, design by contract, crash early, resource balancing, programming by coincidence |
| TPOP | Kernighan & Pike, *The Practice of Programming* | Style, interfaces and resource ownership, error reporting, debugging, boundary testing, performance, portability |
| DDIA | Martin Kleppmann, *Designing Data-Intensive Applications* | Races and isolation, lost updates and write skew, idempotency, timeouts, clocks, fencing, replication lag, schema evolution |
| RI | Michael Nygard, *Release It!*, 2nd ed. | Stability antipatterns and patterns (timeouts, circuit breakers, bulkheads, back pressure, unbounded results), deploy-safe schema and API versioning, logging and health checks |
| UT | Vladimir Khorikov, *Unit Testing: Principles, Practices, and Patterns* | What to test and how, observable behaviour, when to mock, test anti-patterns |
| TDD | Kent Beck, *Test-Driven Development: By Example* | The red/green/refactor cycle, test list, fake it and triangulate, regression and isolated tests |
| WELC | Michael Feathers, *Working Effectively with Legacy Code* | The legacy change algorithm, seams, characterization tests, sprout and wrap |
| SEAG | Winters, Manshreck & Wright, *Software Engineering at Google* | The review process, readability, Hyrum's Law, change size, test design, deprecation, dependencies |
| CS | Adam Tornhill, *Your Code as a Crime Scene* | Hotspots, change coupling, ownership and abandoned code, complexity trends from git history |
| OWASP | *OWASP Code Review Guide* v2 (2017) | Security review method, injection, XSS, authn/authz, CSRF, crypto, logging, sources and sinks |

## Edition and coverage notes

- **DDIA:** the copy used ends partway through chapter 11, so chapter 12 ("The Future of Data Systems", covering the end-to-end argument and enforcing constraints) wasn't used. Idempotency rules rest on chapters 7 and 11.
- **TDD:** the copy used is Beck's 2002 draft. References cite the pattern name ("Fake It", "Regression Test") because the draft's chapter numbers don't match the published book.
- **REF:** the 1st edition (Java examples, 22 smells), translated into language-neutral terms. The 2nd edition (2018) renames some refactorings; the smells are largely the same.
- **OWASP:** the guide predates or underweights SSRF, deserialization, JWT, GraphQL and the supply chain, and recommends some algorithms and headers now considered weak. Those rules are marked *(current practice)*.
- **SEAG:** its numbers (a ~200-line change size, 80/15/5 test mix, one-version rule, 24-hour review turnaround) are tuned to Google's monorepo. The reasoning carries over to other codebases; the exact numbers may not.
- **Thresholds from CC2** (7 parameters, 10 decision points, 3 nesting levels, ~200-line routines, 10-16 character names) are rules of thumb that McConnell himself qualifies.
- **The risk-triage git commands** are adaptations of Tornhill's Code Maat analyses to plain `git log`. The cut-offs (50% coupling, top-N hotspots, 6-month and 2-year windows) are this skill's own defaults.
