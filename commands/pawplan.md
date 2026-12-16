---
name: pawplan
description: Plan approved stories for implementation — mockups for UI-heavy screens, data model, API, and events in {vault}/design, each reviewed by the paw-system-design-reviewer agent, then contracts per service — with a user approval gate after every step.
argument-hint: "[story IDs]"
---

# /pawplan

Plan the stories in `$ARGUMENTS` from approved spec to approved contracts:

```
approved stories → mockups → data model → API → events → contracts
```

## Rules

- Each step follows the skill that owns it; this command only orders the steps and holds the gates.
- **Gate after every step.** Do not start a step until every page or contract from the previous step is `approved` by the user.
- **Review before every design gate.** In steps 4–7, run the design review below on the step's pages before asking the user to approve them.
- **Never assume.** Resolve every undecided point with the `paw-grill` skill.
- **Resume, don't redo.** Skip work whose pages or contracts already exist and are `approved`. Show existing `draft` pages and ask the user to approve or revise them.
- Never commit.

## Design review

1. Spawn the `paw-system-design-reviewer` agent with the absolute design and specs directories, the pages written or changed in the step, and the step name.
2. Show the findings. Resolve its questions with `paw-grill`.
3. Apply only the fixes the user approves, following `paw-system-design`, then run its validator.
4. Ask the user to approve the pages, noting any blocking finding the user chose to keep.

## 1. Check the stories

1. Resolve paths with the `paw-workspace` skill. In parent mode, the parent's `## paw` applies to every repo.
2. Resolve `$ARGUMENTS` to story IDs. If empty, list `approved` stories that have no contracts yet and ask which to plan.
3. Run the `paw-spec` validator on each story. Every story must be `approved` with Open questions `None.`. If any is not, stop and list what is missing; the user finishes it with `paw-spec` first.

## 2. Scope the plan

For each story, determine which steps apply, from its ACs and the existing design and code:

| Story | Mockup | Data model | API | Events | Services |
|---|---|---|---|---|---|

- Mockup applies when the story adds a new screen or page, a new multi-step flow, or a major layout change (the `paw-mockup` skill), or when the user asks.
- List the `_global/` convention pages the applicable steps need.

Confirm the table with the user.

## 3. Conventions

For each needed `_global/` page that is missing or not `approved`, follow `paw-system-design` Set up conventions. Gate.

## 4. Mockups

For each screen in scope, follow `paw-mockup`. Design review. Gate: every screen page `approved`.

## 5. Data model

Follow `paw-system-design` Design the data model, using the screen pages' Data needs as input. Design review. Gate: every entity page and module ERD `approved`.

## 6. API

Follow `paw-system-design` Design the API. Every Data needs row of the approved screen pages must be served. Design review. Gate: every endpoint page `approved`.

## 7. Events

Follow `paw-system-design` Design events. Design review. Gate: every event page `approved`.

## 8. Contracts

1. Follow `paw-contract` Write contracts. Each contract lists the approved design pages it implements under `## Design`. Schema changes get their own contracts, following the `paw-backend` migration rules.
2. Show every written contract. Set each to `approved` only when the user explicitly approves it.

## 9. Report

- Design pages written or changed, by step.
- Contracts with status, in build order (respecting `depends_on`), grouped by service.
- Deferred items and where they were recorded.
- Next step: `/pawbuild` with the story IDs.
