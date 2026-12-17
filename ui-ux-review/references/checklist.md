# Checklist

Keys: Krug, DOET, Garrett, Lupton, RUI-s (see sources.md). `[std]` = web standard (WCAG 2.2 / HTML), not from the books. Numbers after a key are chapters unless marked p.

## A. Understanding and action
- Names are obvious, not clever, branded or internal. [Krug 1]
- What can be clicked looks clickable; what can't doesn't. Links and plain headings don't share a style. [Krug 3]
- Signifiers show where and how to act and don't depend on hover. Flat styling still leaves enough cues. [DOET 1; Krug 10]
- Conventions are kept unless the replacement is as clear or clearly worth learning. [Krug 3]
- Each choice is easy and unambiguous; click count matters less than thought per click. [Krug 4]
- Unavoidable hard choices get help that is brief, timely and unavoidable. [Krug 4]
- The interface projects a correct conceptual model, including where data lives and what happens offline. [DOET 1, pp. 25-32]
- Controls sit near and map naturally onto what they affect. [DOET 1]
- Knowledge needed to act is on screen, not only in memory; experts can still go fast. [DOET 5, p. 216]

## B. Feedback and state
- Every action gets an immediate response; even 0.1 s without one can be disconcerting. [DOET 1, p. 23]
- Feedback says what happened and what to do next, rather than merely that something happened. [DOET 1]
- Feedback is prioritised: routine is quiet, important captures attention, not everything shouts. [DOET 1, p. 25]
- Current state and mode are visible. One control with two meanings needs an unmistakable mode cue. [DOET 5, pp. 177-179]
- The end state is visible: the user can tell the task is done.

## C. Errors and recovery
- Undo first. Where undo is impossible, make the action harder to do. [DOET 5, pp. 199, 203]
- Confirmations name the action AND the object and make the consequences salient. A bare "Are you sure?" fails. They catch slips better than mistakes. [DOET 5, pp. 203-205]
- Easily confused controls differ in look and are kept apart, especially destructive next to routine. [DOET 5, pp. 175, 203]
- Similar sequences with different outcomes diverge early. [DOET 5, p. 174]
- Constraints make the wrong thing impossible where practical: interlock (order), lock-in (don't lose work), lockout (keep out of danger). Not so annoying that people defeat them. [DOET 4, pp. 142-145]
- Values are sanity-checked; unusual ones are queried. [DOET 5, pp. 205-206]
- Interrupted tasks can be resumed with their state intact. [DOET 5, pp. 199-200]
- Errors explain and help the user finish, without scolding; recovery is obvious. [DOET 5, p. 216; Krug 11]

## D. Navigation
- Screen has a name, prominent, framing its content, matching what was clicked. [Krug 6]
- "You are here" is marked with more than one visual difference. [Krug 6]
- Navigation is stable across screens, and reduced on focused forms. [Krug 6]
- Deep levels get the same care as the top. [Krug 6]
- Search, if present, is a box + button + the word "Search" or a magnifier. Scope options wait for results. [Krug 6]

## E. Visual hierarchy and layout
- More important = more prominent; related things look related; nesting shows what is part of what. [Krug 3]
- Regions are clearly defined, so users can ignore what isn't theirs. [Krug 3]
- Noise: no shouting, disorganisation or clutter. Everything is guilty until it earns its place. [Krug 3]
- If the key item doesn't stand out, quiet its competitors before making it louder. [RUI-s 2]
- Hierarchy uses weight and colour as well as size. [RUI-s 2]
- One clear primary action; secondary and tertiary visibly lesser. A destructive action isn't loud unless it is the primary one (as in its confirmation). [RUI-s 2]
- Labels are quieter than the data; drop labels the format makes obvious. [RUI-s 2] (Never drop form labels: see H.)
- More space around groups than within them. [RUI-s 3]
- Spacing, size, shadow and colour values come from a limited scale. Grep the CSS for strays. [RUI-s 1, 3, 5, 6]
- Content is as wide as it needs, not stretched to fill. [RUI-s 3]
- Prefer space, background or shadow over yet another border. [RUI-s 8]

## E2. Colour and palette
- A small palette with clear roles: background, surface, text, muted text, one accent, and semantic success/warning/danger. Near-duplicate shades are merged. [RUI-s 5]
- Greys and shades come from a defined scale, not picked ad hoc per component. [RUI-s 5]
- The accent is reserved for the primary action and key state, so it still stands out. [RUI-s 2, 5]
- Semantic colours mean the same thing everywhere (red is never decoration). [std]
- Coloured text on coloured backgrounds still meets contrast. [std]

## F. Typography
- Each hierarchy level has consistent cues, about three at most; inline emphasis needs only one. [Lupton p. 132]
- Headings sit closer to what they introduce than to what precedes them; levels are unmistakably different. [Krug 3]
- Line length about 45-75 characters. [RUI-s 4]
- Line spacing: 120% is a layout-software default, not a UI target. Loosen as lines get longer, tighten for large text. [Lupton p. 108; RUI-s 4]
- Flush left for reading. Short justified columns open holes; centred text needs deliberate breaks. [Lupton pp. 112-113]
- Long all-caps passages are avoided; caps get extra tracking; lowercase is not spaced out. [Lupton pp. 52, 105]
- Mixed typefaces contrast clearly; near-identical weights or faces look like a mistake. [Lupton p. 54]
- Numbers in columns use uniform-width (tabular) numerals and align right. [Lupton pp. 56-57; RUI-s 4]
- Type isn't stretched or squeezed artificially. [Lupton p. 38]
- Real quotes and apostrophes, single spaces, correct dashes. [Lupton pp. 58, 210]
- Paragraphs use spacing or indent, not both. [Lupton p. 127]
- Mixed sizes on one line share a baseline. [RUI-s 4]

## G. Copy
- Cut half the words, then try again. [Krug 5]
- No happy talk or self-praise. [Krug 5]
- Instructions are removed by making the thing self-explanatory, or cut to the minimum. [Krug 5]
- Scannable: headings, short paragraphs, lists, few highlighted terms. [Krug 3]
- Formats are forgiving: accept spaces, dashes and case. [Krug 11]
- Ask only for information the task needs. [Krug 11]
- Don't hide what people want to know (price, limits, risk, outages). No fake sincerity. [Krug 11]
- Can't do what they want? Say so and acknowledge it. [Krug 11]

## H. Accessibility
- Fix what confuses everyone first. [Krug 12]
- All functions work by keyboard [Krug 12], with a visible focus indicator and sensible order; dialogs take and return focus. [std]
- Every input has an associated label; a placeholder is not a label. [Krug 12; std]
- Real headings in order; alt text, empty for decoration; skip link on pages with long navigation. [Krug 12]
- Native `button`, `a`, `input` before scripted `div`s; icon-only controls have names. [std]
- Contrast: text 4.5:1, large text 3:1, essential UI parts 3:1. [std]
- Nothing is conveyed by colour alone. [std; RUI-s 5]
- Async status and errors are announced (`role="status"` / `alert`). [std]
- Survives 200% text and narrow widths without loss. [Krug 12; std]
- Pointer targets at least 24x24 CSS px or adequately spaced. [std]
- `prefers-reduced-motion` respected for non-essential motion. [std]

## I. States and content
- Empty states explain and offer the next action; hide controls that can't work yet. [RUI-s 8]
- Long names, many items and user images don't break the layout. [RUI-s 7]
- Text over images keeps consistent contrast. [RUI-s 7]
- Icons and screenshots are shown near their intended size. [RUI-s 7]

## J. Scope and goodwill
- The three main things users want are obvious and easy. [Krug 11]
- Each feature serves a stated user need or product goal. Requested features may be symptoms; look for the cause. [Garrett 4]
- Walk a short scenario: persona, need, steps, gaps. [Garrett 4]
- Note anything that drains goodwill: hidden information, rigid formats, needless questions, things in the way, sloppy finish. [Krug 11]
