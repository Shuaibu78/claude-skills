# Claude Code skills

Skills for [Claude Code](https://docs.claude.com/en/docs/claude-code/skills). Copy the folders you want into `~/.claude/skills/` (all projects) or `.claude/skills/` in a repo. Keep them side by side: the skills link to each other with `../<skill>/` paths.

```sh
git clone https://github.com/Shuaibu78/claude-skills.git
cp -R claude-skills/*/ ~/.claude/skills/
```

## My skills

| Skill | What it does |
|---|---|
| [code-quality](code-quality/SKILL.md) | Write and review code using rules distilled from Code Complete, A Philosophy of Software Design, Refactoring, DDIA, Release It!, the OWASP Code Review Guide and others. Includes a git-history risk triage script. |
| [ui-ux-review](ui-ux-review/SKILL.md) | Review a UI for usability, hierarchy, spacing, colour, typography, copy, motion and accessibility, using rules from Krug, Norman, Garrett and Lupton. Recommends a palette for new projects and pulls in the companion skills below for motion, layout shift, worst-case data and mobile. |
| [develop-design](develop-design/SKILL.md) | Build UI from a Figma export, or with no design: plan palette, type, spacing, hierarchy, layout and motion first. Uses the companion skills while building and verifies in the running app. |

## Companion skills from other authors

Included unmodified, each with its license. ui-ux-review and develop-design read them when a review or build reaches their area; you can also run any of them directly.

| Skill | Source | License |
|---|---|---|
| animate, improve-animations, review-animations, find-animation-opportunities, choreograph, remove-animations, interrupt-ui, gestures, animation-performance, emil-design-eng, fix-layout-shift, break-ui, mobile-native, ui-research, pick-ui-library | [emilkowalski/skills](https://github.com/emilkowalski/skills) by Emil Kowalski | MIT |
| web-design-guidelines, react-best-practices, composition-patterns, react-view-transitions | [vercel-labs/agent-skills](https://github.com/vercel-labs/agent-skills) by Vercel | MIT |
| webapp-testing | [anthropics/skills](https://github.com/anthropics/skills) by Anthropic | Apache 2.0 |

react-view-transitions ships its own motion values (400 ms slides, `ease-in` exits). ui-ux-review and develop-design use it for the `<ViewTransition>` API only and take timing and whether to animate at all from `animate` and `review-animations`.

develop-design's [design-direction reference](develop-design/references/design-direction.md) is adapted from Anthropic's [frontend-design](https://github.com/anthropics/skills/tree/main/skills/frontend-design) skill (Apache 2.0).
