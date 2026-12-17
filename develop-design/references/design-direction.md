# Design direction (no design uploaded)

Adapted from Anthropic's frontend-design skill (https://github.com/anthropics/skills, Apache License 2.0, see LICENSE-frontend-design.txt). Modified: light edits for wording and markdown structure. Use it when there is no design to match and you have to choose the look yourself.

Approach this as the design lead at a design studio known for giving every client a distinct visual identity that is not mistaken for anyone else's. This client has already rejected proposals that felt cliché or templated, and is paying for a distinctive point of view: make deliberate, opinionated choices about palette, typography and layout that are specific to this brief, and take aesthetic risk if justified.

## Ground your designs in the subject matter

If the brief does not identify what the product or subject matter is, identify it yourself before designing, and confirm with the client. You can propose one concrete subject, the design's audience and the design's primary job. If your memory holds anything about the client's preferences or what they're building, use it as a hint. The subject's industry, subject matter, materials and vernacular are where distinctive visual choices come from: a design for a toy for girls aged 8–11 will look very different from a dashboard for financial analysts. Build with the brief's real content and subject matter throughout.

## Design principles

For web designs, the hero is the first thing viewers see. Open with the most characteristic thing in the subject's world, in the most fitting form: a headline, an image, an animation, a live demo, an interactive moment or another treatment. Be deliberate: a big number with a small label, supporting stats and a gradient accent is the default treatment, so use it only if it is truly the best option.

Typography carries the personality of the page. You don't need a different typeface for display and body text: use one family or two, and if two, make them clearly distinct.

Choose typefaces deliberately, not the default families you would reach for on any other project, and set a clear type scale following The Elements of Typographic Style, with intentional weights, widths and spacing. When type is used as a headline or visual element, make the type treatment an active part of the design, not a neutral delivery vehicle.

Default to line lengths under 80 characters. Serif typefaces can run slightly longer; give serif body text slightly more line height than sans-serif.

Avoid these default typographic treatments; they are the commonest tells of a generated page:

- Accenting a single word or phrase in a headline (one word in italic, bold or another colour).
- All caps for labels.
- Unnecessary typographic labels above content.

Visual structure is information. Outlines, borders, numbering, eyebrows, dividers and labels should encode something about the content, not decorate it. Numbered markers (01 / 02 / 03) are only right when the content really is a sequence, such as a stepped process or a timeline.

Use motion the user didn't trigger sparingly, only to draw attention. One orchestrated moment (a page-load sequence or a single reveal) lands better than scattered effects; fade-and-slide-up on every section and hover transitions on every card are the generic default and read as AI-generated. Motion that answers a person's action (opening, expanding, confirming) is welcome when it shows what changed.

Consider written content carefully. A brief often has no real content, so you write the copy, and copy can make a design feel as templated as the visuals. See "Writing" below.

## Process: plan, review against the brief, build, critique

For calibration, AI-generated design currently clusters around these traits:

- a warm cream background (near #F4F1EA) with a high-contrast serif display and a terracotta or warm-clay accent (often near #D97757, Anthropic's own Claude accent, so on a user's brief it reads as a tell);
- a near-black background with a single bright acid-green or vermilion accent;
- a broadsheet layout with hairline rules, zero border radius and dense newspaper-like columns;
- the SaaS-card kit: content chopped into identical rounded cards, one border radius on everything regardless of hierarchy, the same soft grey shadow (rgba(0,0,0,.1)) under each, and gradient washes as decoration;
- template chrome that appears whatever the subject: a tracked-out ALL-CAPS eyebrow above every heading; meta strings joined with middle dots ("A · B · C"); labels built as "WORD — fragment"; tinted near-black (#0B0B0B, #111) standing in for black; a monospace face for small data labels; a "→" appended to link and button text.

All of these are legitimate for some briefs, but they are defaults, not choices, and they appear regardless of subject. Where the brief pins down a visual direction, follow it exactly: the brief's own words always win, including when it asks for one of these looks. Where it leaves an axis free, don't spend that freedom on one of these defaults.

Work in two passes. First, write a short design plan from the brief as a compact token system:

- **Colour:** the core base palette as 4–6 named hex values.
- **Type:** the typefaces and their roles.
- **Layout:** a layout concept in one-sentence descriptions and ASCII wireframes, to ideate and compare. Include alignment: left, centred or justified.
- **Principles:** the high-level guidance for what makes this page unique.

Then review the plan against the brief before building. If any part reads like the generic default you would produce for any similar page (work through a similar prompt to see if you arrive somewhere similar), revise that part and say what you changed and why. Only then write the code, following the revised plan.

When writing CSS, watch selector specificity. It is easy to generate classes that cancel each other out (a type selector like `.section` against an element selector like `.cta`), especially for padding and margin between sections.

## Restraint and self-critique

Spend your boldness in one place. Let one element be the memorable thing, keep everything around it quiet and disciplined, and cut decoration that does not serve the brief. Build to a quality floor without announcing it: responsive down to mobile, visible keyboard focus, reduced motion respected, accessible contrast, a harmonious palette. Critique your work as you build, with screenshots where the environment allows. Remember Chanel's advice: before leaving the house, look in the mirror and remove one accessory.

## Writing

Words appear in a design for one reason: to make it easier to understand and use. Bring the same intent and minimalism to copy as to spacing and colour. Before writing anything, ask what the design needs to say and how best to say it.

Write from the end user's perspective. Name things by what users understand, not by how the system is built: a user manages notifications, not webhook config. Describe what something is or does in plain terms rather than selling it. Specific and legible beats clever.

Use active voice. A CTA says exactly what happens: "Save changes", not "Submit". An action keeps its name through the whole flow, so the "Publish" button produces a "Published" toast. Consistent vocabulary is how people learn their way around.

Treat failure and emptiness as moments for direction, not mood. Explain what went wrong and how to fix it, in the interface's voice. Errors don't apologise and are never vague. An empty screen is an invitation to act.

Keep the tone conversational: plain verbs, sentence case, no filler, matched to the brand and audience. Each written element does exactly one job.
