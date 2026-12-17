---
name: code-quality
description: Write and review code to a high standard in any language or repo, using rules distilled from Code Complete, A Philosophy of Software Design, Refactoring, The Pragmatic Programmer, The Practice of Programming, Designing Data-Intensive Applications, Release It!, Unit Testing (Khorikov), TDD (Beck), Working Effectively with Legacy Code, Software Engineering at Google, Your Code as a Crime Scene and the OWASP Code Review Guide. Use in REVIEW mode when asked to review a diff, PR, branch, file or snippet ("review this", "code review", "is this good code", "what's wrong with this", "check before PR"). Use in WRITE mode when writing or changing non-trivial code, refactoring, fixing a bug, or asked to "improve", "clean up", "make production-ready" or "bring this to the highest standard". Not for UI/UX design review.
---

# Code quality

The aim: code that stays correct under failure and concurrency, is secure, is easy to read and change, and is tested where it matters. Two modes share one rule set:

- **WRITE**: follow the principles while writing, then review your own diff before you hand it over.
- **REVIEW**: find what will break, leak, or slow the next change, with evidence and a concrete fix.

## Ground rules (both modes)

1. **Local rules win.** Read the repo's CLAUDE.md, CONTRIBUTING, lint and formatter config, and the user's standing instructions first. Where they conflict with this skill (comments, function size, test style, naming), follow them. Match the conventions already in the code; introduce a new one only if you convert all the old uses. [APOSD 17; SEAG 8]
2. **Priority order:** correctness > security > data integrity under failure > clarity and changeability > tests > performance > style. Never buy a lower one with a higher one.
3. **Numbers are warning flags, not limits:** ~7 parameters, ~10 decision points, 3 levels of nesting, ~200 lines per routine, ~7 fields per class. Use them to prompt a look. [CC2 6, 7, 16, 19]
4. **A book is a reason to look, not proof.** Every finding states a concrete consequence in this code. Taste is not a finding.
5. **Scope.** Change only what the task needs. Mention wider cleanups as suggestions; don't do them unasked. Keep refactoring and behaviour changes in separate commits. [REF 5; WELC 23; SEAG 9]
6. **Comments.** Never narrate what the code does. A why-comment is justified for magic numbers, workarounds, units, deliberate oddities someone would "tidy" back, and public API contracts. If the repo or user restricts comments, list these as candidates instead of adding them. [APOSD 13; CC2 32]

## WRITE mode

1. **Understand before editing.** Read the code you will change, its callers and its tests. Search for an existing helper, client, type or constant before adding one. Name the kind of change (feature, bug fix, refactor, optimisation) and do one kind per commit. [PP 2; WELC 1; SEAG 9]
2. **Get a safety net.** If tests cover the area, work test-first. If not, write characterization tests around the change points first, or sprout/wrap the new code so it can be tested on its own. Steps: [references/write-guide.md](references/write-guide.md) §1.
3. **Design** (new module, API or non-trivial function): sketch two interfaces and pick the deeper one, meaning the simplest interface for the common case that hides the most. Write the interface comment first; if it is hard to describe, redesign. If the existing structure fights the change, refactor first (tests green), then add the feature. [APOSD 4, 11, 15; REF 2]
4. **Build** with the principles below and [references/write-guide.md](references/write-guide.md).
5. **Failure pass.** For every write, external call, job or consumer, answer the questions in [references/failure-modes.md](references/failure-modes.md) §1.
6. **Security pass** for anything touching untrusted input, auth, secrets, files, URLs or money: [references/security.md](references/security.md).
7. **Tests.** Choose what to test and how with [references/testing.md](references/testing.md) §1. A bug fix ships with a test that failed before the fix.
8. **Self-review.** Run REVIEW mode on your own diff and fix every critical and issue finding before reporting. Report what you tested and anything you could not verify.

### The short list to keep in mind

- **Deep modules:** small interface, lots hidden. Avoid shallow wrappers, pass-through methods and splitting things just to make them small. [APOSD 4, 7]
- **Each design decision lives in one place.** Two modules knowing one format, rule or constant is leakage. [APOSD 5; PP 2]
- **Pull complexity down:** handle cases inside the module and default the common case instead of pushing knobs and errors onto every caller. [APOSD 8]
- **Define errors out of existence** where the end state already holds. Never swallow errors that callers need. [APOSD 10]
- **Crash early on the impossible; validate at trust boundaries; check every error return.** [PP 4; CC2 8; TPOP 4]
- **Names say exactly what a thing is or returns.** If a name is hard to pick, the design is unclear. [APOSD 14; CC2 11]
- **Routines do one thing, completely, at one level of abstraction**, with the nominal path obvious and nesting shallow. [CC2 7, 15, 19]
- **No check-then-act on shared state.** Use atomic updates, constraints, locks, idempotency keys. [DDIA 7]
- **Every call out of the process has a timeout; every result set and queue is bounded.** [RI 4, 5]
- **Old and new code and data coexist during every deploy.** Make changes additive (expand, then contract). [DDIA 4; RI 13, 14]
- **Test observable behaviour; mock only unmanaged out-of-process dependencies.** [UT 5, 8]
- **Measure before optimising,** but don't write N+1 I/O or quadratic loops on growing data. [TPOP 7; APOSD 20]
- **Leave the code you touched a little better.** Don't add another special case on top of a mess. [CC2 24; APOSD 3]

## REVIEW mode

1. **Get the change.** Diff against the merge base, including uncommitted work: `git diff $(git merge-base HEAD <base>)`. Read the PR description and the linked ticket. For a lone file or snippet, review it as given and state your assumptions about its context.
2. **Triage.** Run `bash <this skill's dir>/scripts/triage.sh [base-ref]`. It reports change size, which changed files are hotspots, files that usually change with these but are missing from the diff, complexity rising in this diff, and code whose authors have gone quiet. Set the review depth per file with [references/risk-triage.md](references/risk-triage.md) §3. Skip on a snippet or a repo with no history.
3. **Whole-change pass:** is the change necessary? Is it one thing and a reviewable size? Does the description match the diff? Is existing behaviour removed, and does the reason it was added still hold? Would you design it differently, and is the difference worth raising? [SEAG 9]
4. **Per-file pass** with [references/review-checklist.md](references/review-checklist.md). Read beyond the hunk: callers, sibling implementations, the tests, and code that historically changes alongside. For design smells, use [references/smells.md](references/smells.md).
5. **Trace:**
   - each untrusted input from source to sink ([references/security.md](references/security.md) §1);
   - each write, external call and job through the failure questions ([references/failure-modes.md](references/failure-modes.md) §1);
   - each test against [references/testing.md](references/testing.md).
6. **Verify every finding before reporting it.** It must complete: *"When [situation], [what goes wrong] because [code at file:line]."*
   - Before calling something missing, confirm it isn't already handled elsewhere (middleware, a base class, the framework, a DB constraint).
   - Confirm cheap claims with grep, a type check or running the tests.
   - Drop what you can't substantiate, or ask it as a question.
7. **Report** as below. Don't post comments to GitHub or edit code unless asked.

### Report format

Start with a one-line verdict: ship, ship after fixes, or rework. Group findings by severity, most severe first:

- **critical**: data loss or corruption, a security hole, a cross-tenant leak, a crash on a common path, a deploy that breaks running instances.
- **issue**: a bug in an edge or failure path, a race, a missing timeout or bound, new logic without tests, a design problem that will cost real effort soon.
- **suggestion**: a design or readability change with a clear payoff.
- **nitpick**: minor naming or style a formatter doesn't cover. Keep these few.
- **question**: needs the author's or a product decision, or information you lack.

Format each finding as: `file:line`, then the problem, the consequence, the fix, and the [source]. End with what you checked and couldn't verify (e.g. "didn't run the integration tests"). Mention a strength only when it's real and specific.

## When the books disagree

| Question | Resolution |
|---|---|
| **Function length** | Don't flag length alone. Ousterhout accepts long, deep, readable functions. Flag conjoined methods, mixed abstraction levels, deep nesting and many decision points instead. [APOSD 9; CC2 7] |
| **Comments** | Use interface comments and why-comments; never narration. Rewrite unclear code rather than explaining it. Repo rules override. [APOSD 12-13; TPOP 1; CC2 32] |
| **Duplication** | Apply the rule of three. DRY applies to knowledge, not to look-alike text. Tests prefer DAMP (readable repetition) over DRY. [REF 2; PP 2; SEAG 12] |
| **Generality** | Make the interface somewhat general and keep the functionality limited to today's needs. Don't build speculative hooks. [APOSD 6; REF 3] |
| **Errors** | Define away the errors nobody needs to see; make the important ones loud; never swallow failures that signal lost data or failed external work. [APOSD 10; PP 4] |
| **Mocks** | Use them for unmanaged boundaries only. In a mock-heavy codebase, flag only mocks of in-process or managed dependencies; don't demand a rewrite. [UT 5; SEAG 13] |
| **Strict consistency and isolation** | Use constraints and atomic statements for single-row rules. Reserve locks and serializable isolation for rules that span rows. Compensation can be acceptable if the business agrees. [DDIA 7, 9] |
| **Improve vs scope** | Suggest the cleanup; don't require large unrelated refactors in the same change. [APOSD 3; SEAG 9] |
| **Google-scale numbers** | Keep the reasoning and adapt the numbers (the 200-line change size, the 80/15/5 test mix). [SEAG 1] |

Sources, tags and edition notes: [references/sources.md](references/sources.md).
