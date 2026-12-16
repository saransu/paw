---
name: paw-design
description: >-
  Visual design rules for paw frontends: use the project's theme tokens for
  every visual value, the 4px spacing grid with proximity grouping, standard
  typography and color rules, contrast, data states, and responsive layout.
  Use when designing, mocking up, building, or reviewing any user interface,
  screen, page, or component; choosing spacing, font sizes, or colors; or
  adding a design token. Also load it whenever another paw skill, command, or
  agent produces or reviews UI. Triggers: "style this page", "build the
  settings screen", "review the UI", "which color should this be".
---

# paw-design

Load [the rules](references/rules.md) before producing or reviewing any UI.

## Hard rules

1. **Tokens only.** Every visual value comes from the project's theme tokens: color, font size, font weight, line height, border radius, gap, padding, margin, shadow, breakpoint, and any other value the theme defines.
2. **New tokens are explicit.** If no token fits and a new value is really needed, add it to the theme as a named token, never inline. Report every added token: name, value, and why no existing token fits.
3. **Never assume.** If the theme cannot be found, a needed token category is missing, or existing UI contradicts these rules, resolve it with the `paw-grill` skill. When existing code contradicts a rule, ask which to follow, each time.

## Find the theme

Before designing, locate the project's tokens and record their source files:

- CSS custom properties (`:root { --… }`), Sass or Less variables.
- Tailwind config (`theme`, `theme.extend`) or CSS-first `@theme` blocks.
- Theme objects (`theme.ts`, `tokens.json`, design-token files, component library theme providers).

List the token categories found (color, typography, spacing, radius, shadow, breakpoints). A category the work needs but the theme lacks is a `paw-grill` item; never fill it with ad-hoc values.

## Check

Before reporting UI as done, check it against every rule in [the rules](references/rules.md) and list each new token added.
