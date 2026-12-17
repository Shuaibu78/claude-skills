---
name: develop-design
description: Build UI from uploaded Figma exports or design screenshots, matched to the design and verified in the running app. Use when the user uploads design images and says "develop the ui/ux of the design", "build this design", "implement this from Figma" or similar.
---

# Develop the UI/UX of an uploaded design

Build this from the attached Figma export.

## Design

- Export scale: 1.5x (divide measured pixels by 1.5 for CSS px), unless the user gives another scale.
- Frame width: 1440 px, unless the user gives another. Also make it work on tablet (768), mobile (375) and laptop (1100).
- Scope: work it out from the design (page name, drawer, tabs, states shown). If the scope is unclear, ask before building.
- Build every state each component can have, even ones the design doesn't show: empty, loading, error, no results, disabled, long text.

## Domain rules first

- Base statuses, labels, deadlines and flows on the domain rules and regulations that apply to the product. Where the design conflicts with them, follow the rules and tell the user.
- Confirm each rule from primary sources (official regulations and guidance) and cite the section and source link in the PR description.

## Reuse

- Use the existing components: Button, Table, Card, Badge and others from the project's component library.
- Use existing design tokens; don't hardcode a value that has a token.
- If something in the design has no matching component, tell the user before building a new one.

## Verify loop

1. Build it.
2. Run the app and screenshot the result at the frame width above.
3. Compare against the Figma export section by section: layout, spacing, type size and weight, colours, alignment, icons.
4. List each mismatch you find, fix it, then re-screenshot.
5. Repeat until no visible differences remain (max 4 rounds), then show the user the final screenshot next to the design and list anything you couldn't match and why.
6. Run the ui-ux-review skill on the running page and fix or report what it finds.
