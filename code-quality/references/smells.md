# Design smells

There are two catalogues. Fowler's smells show up in method and class structure; Ousterhout's red flags show up in module design. A smell is a reason to look closer, not a verdict. It becomes a finding only when you can name the cost: a change that will be hard, a bug it invites, or a reader it confuses.

## 1. Fowler: bad smells in code [REF 3]

| Smell | How to spot it in a diff | Usual fix |
|---|---|---|
| **Duplicated code** | A new block that nearly copies existing code with a few values changed; the same expression in sibling classes | Extract a function or class and call it from both. If two algorithms do the same job, keep the clearer one. Tolerate the 2nd copy and unify at the 3rd (rule of three). |
| **Long method** | A block needs a comment to explain it; a loop body or condition needs a label; many temps and parameters | Extract a function named for its intent; replace temps with queries; decompose conditionals. What matters is the gap between what the code does and how it does it, not the line count. |
| **Large class** | Many fields, especially groups with a shared prefix or used only sometimes | Extract a class for each cohesive group. |
| **Long parameter list** | 4+ parameters, several pulled from the same object; the signature changes every time a new value is needed | Pass the whole object, introduce a parameter object, or have the callee ask a collaborator it already knows. |
| **Divergent change** | One unit edited for unrelated reasons ("new DB" touches 3 methods, "new product type" touches 4 others) | Extract a class per reason to change. |
| **Shotgun surgery** | One conceptual change edits many files | Move the scattered behaviour into one unit. |
| **Feature envy** | A method calls several getters on another object | Move it to the class that owns the data. |
| **Data clumps** | The same 3-4 values appear together in fields and signatures | Make them a type. Test: if you delete one value, do the others still make sense? |
| **Primitive obsession** | Money, ids, ranges, statuses or phone numbers as bare strings or numbers; arrays whose slots mean different things | Use a value object, enum or type. |
| **Switch statements** | The same switch or if-chain on a type or status appears in several places | Polymorphism, a lookup table, or a null object. A few stable cases in one place are fine. |
| **Parallel hierarchies** | Every subclass in one tree needs a twin in another | Make one hierarchy refer to the other, then fold it in. |
| **Lazy class** | A unit too small to justify itself | Inline it. |
| **Speculative generality** | Hooks, options, abstract bases or parameters nothing uses; code only tests call | Delete it, inline it, or remove the parameter. |
| **Temporary field** | A field set only during one algorithm or code path | Extract a class or method object. |
| **Message chains** | `a.b().c().d()` | Hide the delegate at a useful point, or move the caller's use down the chain. |
| **Middle man** | Half or more of a class's methods just delegate | Talk to the real object. |
| **Inappropriate intimacy** | Two classes reaching into each other's internals; bidirectional links | Move members, make the link one-way, or extract the shared part. |
| **Alternative classes, different interfaces** | Two classes do the same job with different method names | Align the names and signatures. |
| **Incomplete library class** | Helpers that compensate for a library appear at many call sites | Wrap the library in one place. |
| **Data class** | Only fields and accessors, with other code manipulating the data | Encapsulate it and move the behaviour in. Return read-only views of collections. |
| **Refused bequest** | A subclass overrides inherited methods to throw or do nothing | Use delegation instead of inheritance. If it merely ignores what it inherits, the smell is usually too faint to act on. |
| **Comments as deodorant** | A long comment explains muddled code | Extract and rename until the comment is unnecessary. Keep the comment if it explains why. |

## 2. Ousterhout: red flags [APOSD]

| Red flag | Meaning |
|---|---|
| **Shallow module** | The interface isn't much simpler than the implementation. (ch 4) |
| **Information leakage** | One design decision is reflected in several modules, e.g. two classes that both know a file format. (ch 5) |
| **Temporal decomposition** | Code is split by execution order (read, parse, write) instead of by knowledge, so the same knowledge appears in several places. (ch 5) |
| **Overexposure** | Using the common features requires knowing about the rare ones. (ch 5) |
| **Pass-through method** | A method only forwards to another with a similar signature. Dispatchers, and sibling implementations of one interface, are fine. (ch 7) |
| **Repetition** | A nontrivial piece of code is repeated; the abstraction is missing. (ch 9) |
| **Special-general mixture** | Special-purpose code is tangled into a general mechanism. (ch 9) |
| **Conjoined methods** | You can't understand one method without reading the other. (ch 9) |
| **Comment repeats code** | Everything the comment says is obvious from the adjacent code. (ch 13) |
| **Implementation documentation contaminates interface** | An interface comment describes internals that callers don't need. (ch 13) |
| **Vague name** | The name is too imprecise to convey much. (ch 14) |
| **Hard to pick name** | No precise name fits, so the entity probably lacks a clean design. (ch 14) |
| **Hard to describe** | A complete description would be long, so the design is probably wrong. (ch 15) |
| **Nonobvious code** | A quick read doesn't reveal the behaviour or meaning. (ch 18) |

Ousterhout also warns about:
- adjacent layers that offer the same abstraction (ch 7);
- pass-through variables threaded through three or more layers that don't use them (ch 7);
- decorators that forward almost everything (ch 7);
- generic containers (pairs, tuples, maps used as structs) returned across boundaries (ch 18);
- one variable name used for two different things (ch 14).

## 3. Code Complete's reasons to refactor [CC2 24]

These overlap Fowler. The additions:
- **Tramp data:** values passed through routines only so they can be passed on.
- **Parallel modifications:** the same edit has to be made to several case statements.
- **A routine that uses another class's features more than its own.**
- **Public data members.**
- **Globals.**
- **Code that might be needed someday.**

## 4. When the books disagree

- **Fowler wants very small methods named for their intent. Ousterhout warns against classitis and splitting for its own sake.** Extract when the piece is cleanly separable and the name removes the need to read the body. Keep code together when splitting would create conjoined methods.
- **Fowler lets the second copy stand (rule of three). Ousterhout treats any nontrivial repetition as a red flag.** Flag the third copy, or the second when it encodes the same knowledge (a rule or a format). Don't extract one- or two-line snippets, or helpers that would need long parameter lists.
- **Middle man vs Law of Demeter:** hiding every link in a chain creates middle men. Hide the chain only at the point where it makes sense.
