---
name: paw-frontend
description: >-
  Frontend coding conventions for paw projects: separate logic from display,
  one component per file, when to reuse a component and when to clone it,
  tests for reusable components and the logic layer, accessible markup, data
  states, and translation scope. Use when writing, refactoring, or reviewing
  frontend code: components, pages, hooks, state, helpers, or styles. Visual
  rules are in the paw-design skill. Triggers: "build the order list
  component", "refactor this page", "should I reuse this component",
  "review the frontend code".
---

# paw-frontend

Visual decisions follow the `paw-design` skill. Screens with an approved screen page in `{vault}/design` follow that page and its mockup (the `paw-system-design` skill).

## Hard rules

1. **Separate logic from display.** Display components render the data and callbacks they receive; they do not fetch data, hold business rules, or transform data beyond formatting for display. Data fetching, state, business rules, and transformations live in the logic layer (hooks, stores, services, helpers, as the framework names them).
2. **One component per file.** Every reusable component has its own file.
3. **Reuse at two.** Extract a reusable component when the same UI with the same behavior is needed in two places.
4. **Clone when behavior diverges.** When places need different behavior, give each its own component. Do not add flags or conditionals to make one component serve different behaviors.
5. **Never assume.** Resolve every undecided point with the `paw-grill` skill. When existing code contradicts these rules, ask which to follow, each time.

## Tests

- Every reusable component has tests for its rendering and its behavior (interactions, states, callbacks).
- Every unit in the logic layer has tests: helpers, formatters, hooks, stores, services.
- Use the project's test framework and patterns.

## Accessible markup

- Use semantic elements for their purpose: `button` for actions, `a` for navigation, headings in order, lists for lists, `table` for tabular data.
- Every form control has an associated label. Errors are linked to their field.
- Everything is operable by keyboard. Dialogs move focus in, trap it, and return it on close.
- Images that carry meaning have alt text; decorative images have empty alt text.

## Data states

Implement the loading, empty, and error state of every data view as `paw-design` defines them.

## Text

- Text may be hard-coded unless the project scope explicitly requires translation.
- When translation is required, every user-facing string comes from the translation source; none is hard-coded.

## Check

Before reporting frontend work as done, confirm each rule above and list any exception the user approved.
