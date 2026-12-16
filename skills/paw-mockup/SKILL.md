---
name: paw-mockup
description: >-
  Mock up a screen as 2–3 static HTML layout options in one Artifact, after
  interviewing the user on the intended experience (users, primary task, data
  and input size, priorities), built from the project's own theme tokens and
  components; let the user choose, refine the chosen option until approved,
  and record it as a screen page in {vault}/design. Use before designing the API for a story that adds a new
  screen or page, a new multi-step flow, or a major layout change, or whenever
  the user asks for a mockup first. Triggers: "mock up the checkout", "show me
  layout options", "mockup first", "what could this screen look like".
---

# paw-mockup

## When to run

Run for an approved story that adds any of the following, or whenever the user asks for a mockup:

- A new screen or page.
- A new multi-step flow (wizard, checkout, onboarding).
- A major layout change to an existing screen.

Otherwise, do not mock up.

## Hard rules

1. **Never assume.** Resolve every undecided point (which screens, entry points, what data each shows, actions) with the `paw-grill` skill.
2. **UX before layout.** Build no option until the [UX interview](references/ux-interview.md) is resolved. Every option must serve the stated primary task, data and input size, and priorities.
3. **Approved stories only.** Mock up only stories that are `approved` with Open questions `None.`. Show only data and actions the stories' ACs require; never invent fields.
4. **The project's look, not a new one.** Follow the `paw-design` skill. Use the project's theme tokens and re-create its reusable components faithfully. These override any default styling guidance for artifacts.
5. **Options differ in layout.** Each option is a different structure for the same content and data (e.g. table vs cards vs split view), each a credible answer to the UX decisions. Cosmetic variations are not options.
6. **Approve only on the user's word.** The screen page is written only after the user approves the refined mockup.

## Settings

Read `vault` and `services` from `## paw` in the project's CLAUDE.md. Screen pages live in `{vault}/design`; follow the `paw-system-design` skill for their format. If a needed key is missing, stop, ask the user for the value, and offer to add it to `## paw`.

## Steps

1. **Understand the screen.** Read the stories, the module's existing screen pages, and the related screens in the code. Confirm with the user which screens to mock up and what each must show and do.
2. **Interview for UX.** Resolve every item in [the UX interview](references/ux-interview.md) with `paw-grill`, per screen. Pre-fill what the stories and existing screens answer and show it for confirmation. Summarize the resulting UX decisions before building.
3. **Collect the project's look.** Load `paw-design` and find the theme. List the reusable components the screen will use, with their source files, and read their styles and markup. If the theme or a needed component cannot be found, ask.
4. **Check responsiveness.** Use the device answer from the UX interview and whether the app explicitly supports mobile (its CLAUDE.md or specs). If they conflict or are unknown, ask.
5. **Build the mockup.** One Artifact with 2–3 options:
   - Each option is labeled with a short name and states which UX decisions it favors and what it gives up.
   - Main state only, with realistic data at the typical volume from the UX interview, plus at least one maximum-length value, so wrapping and truncation are visible.
   - The primary action and the at-a-glance information are placed as the UX decisions require.
   - Theme tokens as CSS custom properties with the project's token names; components re-created with the project's markup structure and styles.
   - If the app supports mobile, each option also shows a ~400px width view.
   - Note anything the static page cannot reproduce exactly (e.g. a font not available from Google Fonts, replaced by a named fallback).
6. **Let the user choose.** Ask which option to take forward, or which parts to combine.
7. **Refine until approved.** Apply the user's feedback to the chosen option and republish to the same Artifact URL. Repeat until the user approves.
8. **Record it.** Draft the screen page per `paw-system-design`: the UX decisions, the mockup URL, chosen option and why, rejected options and why, components (reused or new, with source), tokens added, and data needs per AC. Show it; write it with `status: draft` after the user approves its content, then run the `paw-system-design` validator. Set `approved` only on the user's explicit approval of the page.
9. **Report:** the screen page path, new components, new tokens, and the data needs that API design must serve.
