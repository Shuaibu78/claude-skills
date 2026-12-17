---
name: ui-ux-review
description: Review a user interface (running app, screenshot, mockup or frontend code) for usability, interaction, visual hierarchy, spacing, colour, typography, copy, motion and accessibility problems, using rules drawn from Krug, Norman, Garrett and Lupton. Use when the user asks for a design review, UI/UX review, usability critique, "does this look good", "why is this screen confusing", "review this page/flow/form/component", or wants design feedback before shipping frontend work. Not for code-correctness review.
---

# UI/UX design review

Find what will stop, confuse or harm a real user, show the evidence, and propose a specific fix. Review only; edit code when the user asks for fixes.

## 1. Set up

1. **Scope and user.** From the request, README and code, write one sentence: *who* uses this, *to do what*, *under what conditions* (rushed, stressed, first time, daily). Name the 1-3 main tasks. Ask only if you cannot infer them.
2. **Get evidence, best available first:** running app > screenshots > mockup > code. Try to run it and look; follow the project's own instructions. Reading CSS shows what was declared, not what the user sees.
3. **Label your evidence.** Every finding is *seen* (observed on screen), *measured* (computed), or *inferred* (from code). Never describe a screen you have not seen as if you had. If you only had code, say so at the top.
4. **List the states** each screen can have: empty, one item, many items, long text, loading, slow, error, offline, success, disabled, narrow window, zoomed text. Check the ones that exist; report important ones nobody designed.

## 2. First look (before any detail)

- **Squint test:** blur your view. What stands out first, second, third? Does that match the main task? [Krug 3; RUI-s]
- **Trunk test:** dropped on this screen cold, can you tell what product this is, what screen, the main sections, your options here, where you are, and how to search (if it needs search)? [Krug 6]
- **Big picture:** on an entry screen, is it clear within seconds what this is and where to start? [Krug 7]
- **Question marks:** note each moment you had to stop and think. These are raw findings. [Krug 1]

## 3. Walk each main task

At every step ask Norman's seven questions. A "can't tell" is a finding. [DOET 2, pp. 71-72]

| Stage | The user asks | If unanswered, look at |
|---|---|---|
| Goal | What do I want to accomplish? | conceptual model, scope |
| Plan | What are my alternatives? | discoverability |
| Specify | What can I do now? | signifiers, constraints |
| Perform | How do I do it? | mapping, affordance |
| Perceive | What happened? | feedback |
| Interpret | What does it mean? | feedback wording, model |
| Compare | Is this okay? Am I done? | visible end state |

Then walk it again doing the wrong thing at each step: wrong input, wrong item, interrupted halfway, double click, back, connection lost.

## 4. Check the details

Read [references/checklist.md](references/checklist.md) and apply every section that fits. Measure contrast for text and essential control boundaries:

    node <this skill's dir>/scripts/contrast.mjs '#777' '#fff'

Colours with alpha must be flattened onto their real background first; the script takes solid hex only.

Hierarchy, spacing and flow are not optional extras: apply checklist sections D (navigation), E (hierarchy and spacing) and the task walk in step 3 on every review, not only colour.

### Palette

Collect the colours in use (theme file, CSS variables, or `grep -rhoE '#[0-9a-fA-F]{3,8}\b' <styles> | sort | uniq -c`). Then:

- **New project, or no consistent palette** (many near-duplicate colours, no clear roles, accents competing): recommend a palette. Give 4–6 named hex values with roles (background, surface, text, muted text, accent) plus success, warning and danger colours, each text pair contrast-checked, and say which findings it fixes. Fit it to the product's subject and audience, not a generic default.
- **Established product with a design system:** don't propose a rebrand. Flag only palette problems with a user consequence (failed contrast, meaning by colour alone, an accent that competes with the primary action, too many near-duplicate shades), and fix them within the existing palette.

### Companion skills

These skills sit next to this one in the skills folder. When a review touches their area, read the named file (`<this skill's dir>/../<skill>/SKILL.md` and the references it names) and apply its rules. Their findings go into this report with the same evidence and severity rules, not as a separate report. Each can also be run on its own.

| When the UI has | Read and apply | What it adds |
|---|---|---|
| Any animation or transition | `review-animations` (SKILL.md + STANDARDS.md) | The ten motion standards and exact easing/duration values. Put motion findings in a Before / After / Why table under their severity. |
| State changes that teleport (content pops in, panels with no origin) | `find-animation-opportunities` | Its four-question gate. Suggest at most 4, and only ones that pass. |
| Motion that makes it feel slow, or motion on keyboard and 100+/day actions | `remove-animations` (its gate only; don't edit in a review) | Which motion to delete or reduce. |
| Several elements animating together | `choreograph` | One entrance per container, non-uniform stagger, what stays still. |
| Menus, dialogs, drawers, toggles | `interrupt-ui` (its "What you see / Cause / Fix" table) | Whether each can be reversed mid-animation. |
| Drag, swipe, sheets | `gestures` | 1:1 tracking, velocity dismissal, touch checklist. |
| Janky or stuttering motion | `animation-performance` (symptom table) | Which property or thread causes it. |
| Content that jumps on load or after a click | `fix-layout-shift` (CATALOG.md) | The cause for each kind of shift. |
| Lists, cards, tables or anything rendering user data | `break-ui` (CATALOG.md, failure signatures) | Realistic worst-case values to check states against: long names, unbreakable emails, 0 and 1 items, missing fields. |
| A phone-facing web app | `mobile-native` (symptom table) | Sticky hover, input zoom, 100vh, safe areas, tap delay. |
| Frontend code to check line by line | `web-design-guidelines` (references/command.md) | Vercel's rule list for accessibility, forms, focus, typography and copy. Where it conflicts with the project's copy style (it asks for Title Case), the project wins. |
| Component polish (press states, popover origin, tooltips) | `emil-design-eng` (review checklist) | Interaction details. |
| React `<ViewTransition>` or route transitions | `react-view-transitions` (troubleshooting.md) for why one doesn't fire; judge the motion itself with `review-animations`, whose values win | Broken or missing morphs, transitions firing on every refresh or keystroke. |
| Slow loads, flicker on hydration, or input lag in React/Next.js | `react-best-practices` (the waterfall, bundle, hydration and re-render rules) | The code cause behind what the user feels as slowness. |

If a companion file is missing, carry on with this skill alone and say which check you skipped.

To see the running app, `webapp-testing` drives a headless browser for screenshots at each width and state.

A review stays a review: name the skill that would fix a finding (`improve-animations` for a codebase-wide motion plan, `fix-layout-shift`, `interrupt-ui`, `break-ui`, `mobile-native`) instead of applying it.

## 5. Find the level of the problem

Place each important finding on Garrett's planes: **strategy > scope > structure > skeleton > surface**. Each plane constrains the ones above it, so fix at the lowest plane where the cause lives. Do not prescribe a colour change (surface) for a step that should not exist (structure). Symptoms sharing a cause become one finding. [Garrett 2]

## 6. Filter

Drop a finding unless you can complete: **"[user] trying to [task] will [consequence] because [cause on screen]."**

- Taste is not a finding. "I would use blue" is dropped.
- Breaking a rule on purpose can be right. Clarity beats consistency [Krug 3]; dense screens can be correct [Lupton p. 99; RUI-s]. Ask what the choice buys before flagging it.
- Assume someone had a reason. If you cannot propose something better, raise it as a question. [DOET 2, p. 73]
- Never blame the user for an error; ask what in the design invited it. [DOET 5]
- A book is a reason to look, not proof. Do not invent statistics, studies or user quotes. Only testing with people confirms a usability problem; say when a finding needs that.

## 7. Report

Severity is consequence x reach, not how ugly it is:

- **Critical**: blocks a main task, loses data, exposes something private, causes an irreversible unintended action, or shuts out keyboard/screen-reader users from a main task.
- **Major**: likely error, wrong belief about state, or serious hesitation on a main task.
- **Minor**: friction or inconsistency the user gets past.
- **Polish**: craft. At most three, and only if nothing bigger crowds them out.

Format:

    **Verdict:** one or two sentences. Can the user do the main task? What is the biggest risk?
    **Reviewed:** what, how (ran it / screenshots / code only), what was not checked.

    ### Critical | Major | Minor | Polish
    **N. Problem in plain words** - file:line or screen location
    - User impact: [user] trying to [task] will [consequence] because [cause]
    - Evidence: seen / measured / inferred, with the detail
    - Fix: the concrete change (exact copy, value, control or step)
    - Why: principle [source]

    ### Palette (only when recommending one)
    | Name | Hex | Role | Contrast on background |

    ### Working well
    Up to three things worth protecting, so fixes do not break them.

    ### Needs a person
    Questions for the owner, and what to test with real users.

Order by severity, then by fix value. Prefer ten solid findings to thirty thin ones. If it is good, say so and stop. When the report is for stakeholders, phrase each fix as "[change] will affect [goal] because [reason]" [Greever 7, p. 132], without claiming certainty.

## Citations

Use the keys and page conventions in [references/sources.md](references/sources.md). Cite only rules listed there or in the checklist. `RUI-s` is an unofficial summary: never present it as the book.
