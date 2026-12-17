# Claude Code skills

Skills for [Claude Code](https://docs.claude.com/en/docs/claude-code/skills).

| Skill | What it does |
|---|---|
| [code-quality](code-quality/SKILL.md) | Write and review code using rules distilled from Code Complete, A Philosophy of Software Design, Refactoring, DDIA, Release It!, the OWASP Code Review Guide and others. Includes a git-history risk triage script. |
| [ui-ux-review](ui-ux-review/SKILL.md) | Review a UI for usability, hierarchy, typography, copy and accessibility, using rules from Krug, Norman, Garrett and Lupton. Includes a WCAG contrast checker. |
| [develop-design](develop-design/SKILL.md) | Build UI from a Figma export or design screenshots and check it against the design in the running app. |

## Install

Copy a skill folder into `~/.claude/skills/` (for all projects) or `.claude/skills/` in a repo:

```sh
git clone https://github.com/Shuaibu78/claude-skills.git
cp -R claude-skills/code-quality ~/.claude/skills/
```
