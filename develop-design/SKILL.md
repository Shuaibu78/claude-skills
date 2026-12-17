---
name: develop-design
description: Build UI from uploaded Figma exports or design screenshots (matched to the design), or with no design at all (choose the palette, type, spacing, hierarchy and layout for the project first), then verify it in the running app. Use when the user uploads design images and says "develop the ui/ux of the design", "build this design", "implement this from Figma", or asks to design or build a page, screen, flow or app without a design ("design a landing page", "build the UI for X", "make this look good").
---

# Develop the UI/UX of a design

Pick the mode:

- **From a design:** images or a Figma export are attached. Follow "From a design", then the shared sections.
- **No design:** nothing attached. Follow "No design: plan first", then the shared sections. Don't write UI code until the plan is reviewed.

## From a design

- Export scale: 1.5x (divide measured pixels by 1.5 for CSS px), unless the user gives another scale.
- Frame width: 1440 px, unless the user gives another. Also make it work on tablet (768), mobile (375) and laptop (1100).
- Scope: work it out from the design (page name, drawer, tabs, states shown). If the scope is unclear, ask before building.
- Build every state each component can have, even ones the design doesn't show: empty, loading, error, no results, disabled, long text.

## No design: plan first

Read [references/design-direction.md](references/design-direction.md) and follow it.

1. **Subject, audience, primary job.** Work them out from the request, README, existing code and memory. If unclear, propose one of each and confirm with the user.
2. **Look at what exists.** If the project already has tokens, a theme or a component library, use them; the plan covers only what is missing. Propose a palette change only if the existing one fails contrast or has no clear roles, and ask before changing it.
3. **Write the plan and show it to the user:**
   - **Colour:** 4–6 named hex values with roles (background, surface, text, muted text, accent), plus success, warning and danger colours. Check every text/background pair and the accent on its background with the ui-ux-review skill's `scripts/contrast.mjs`: text 4.5:1, large text and UI parts 3:1. Meaning never rides on colour alone.
   - **Type:** one or two families with roles, and a type scale (sizes, weights, line heights).
   - **Spacing:** one scale (for example 4, 8, 12, 16, 24, 32, 48, 64). More space between groups than within them.
   - **Hierarchy:** per screen, what is seen first, second and third, and the single primary action.
   - **Layout:** an ASCII wireframe per screen at desktop and mobile, with alignment.
   - **Flow:** the steps of each main task, including empty, loading, error and success states.
   - **Motion:** the few moments that animate, each passed through the gate in `find-animation-opportunities` (frequency, purpose, speed, function). Nothing animates on keyboard actions or 100+/day surfaces. Name the easing and duration tokens (`--ease-out`, `--ease-in-out`, `--ease-drawer` from `animate`), unless the project already has its own.
4. **Review the plan** against the brief and the generic-defaults list in the reference. Revise any part you would have produced for any similar brief, and say what you changed.
5. **Tokens first.** Put colour, type, spacing and motion in one place (CSS variables or the theme file) before building components, and use only those values.
6. Build at 1440 px and make it work on tablet (768), mobile (375) and laptop (1100), with every state from step 3.

## Domain rules first

- Base statuses, labels, deadlines and flows on the domain rules and regulations that apply to the product. Where the design conflicts with them, follow the rules and tell the user.
- Confirm each rule from primary sources (official regulations and guidance) and cite the section and source link in the PR description.

## Reuse

- Use the existing components: Button, Table, Card, Badge and others from the project's component library.
- Use existing design tokens; don't hardcode a value that has a token.
- If something needs a component that doesn't exist, tell the user before building a new one.

## Companion skills (both modes)

These skills sit next to this one in the skills folder. When the work reaches their area, read `<this skill's dir>/../<skill>/SKILL.md` (and the references it names) and follow it. If one is missing, carry on and say which rules you skipped.

| When you are building | Follow |
|---|---|
| Any animation or transition | `animate` (and its RECIPES.md for buttons, dropdowns, tooltips, modals, drawers, toasts, accordions) |
| Several elements entering or changing together | `choreograph` |
| Drag, swipe, sheets, hold-to-confirm | `gestures` |
| A component the project doesn't have yet (toast, drawer, command menu, OTP input) | `pick-ui-library`, after checking what the project already uses |
| A screen that will be used on phones | `mobile-native` (its Baseline section) |
| A pattern you're unsure how the best products handle | `ui-research`, before building |
| React components with variants or shared state (avoid boolean-prop sprawl) | `composition-patterns` |
| React or Next.js pages, data fetching, anything that affects load time | `react-best-practices` (CRITICAL and HIGH rules first: waterfalls, bundle size, server) |
| Route, shared-element or list transitions with React's `<ViewTransition>` | `react-view-transitions` for the API and wiring only. Whether a transition exists, its easing and its duration come from `animate`: no transitions on frequent in-app navigation, tab switches or keystroke filtering; no `ease-in`; UI under 300 ms; reduced motion keeps an opacity fade instead of zeroing everything. |

## Verify loop

1. Build it.
2. Run the app and screenshot the result at the frame width above. If no browser tool is set up, use `webapp-testing` to drive a headless browser.
3. Compare section by section: layout, spacing, type size and weight, colours, alignment, icons. From a design, compare against the Figma export. With no design, compare against the plan and the reference's restraint rules.
4. List each mismatch you find, fix it, then re-screenshot.
5. Repeat until no visible differences remain (max 4 rounds), then show the user the final screenshot (next to the design, if there is one) and list anything you couldn't match and why.
6. Stress the states: feed lists, cards and tables the worst-case values in `break-ui`'s CATALOG.md (long names, unbreakable emails, 0 and 1 items, missing fields), at 320 px and 200% zoom. Fix what breaks.
7. If the screen animates, check it against `review-animations` (SKILL.md and STANDARDS.md) and interrupt each animation halfway as `interrupt-ui` describes. If the screen loads data, reload it on a throttled connection and look for content that jumps (`fix-layout-shift` CATALOG.md).
8. Run the ui-ux-review skill on the running page (it also pulls in these companion skills) and fix or report what it finds.
