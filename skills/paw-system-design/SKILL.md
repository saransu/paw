---
name: paw-system-design
description: >-
  Design and maintain the system design tree in {vault}/design: approved
  screen designs (one page per screen), project-wide
  API, data, and event conventions, data models (one page per entity, business
  behavior first), the API spec (one page per endpoint), and events (one page
  per event). The tree is the
  current-state reference for the running system. Use when designing a data
  model, database schema, tables, entities, API endpoints, or events for
  approved stories; deciding API or database conventions; changing an approved design;
  updating the design after a contract is done; or validating design pages.
  Also load it whenever another paw skill, command, or agent reads or writes
  the design tree. Triggers: "design the data model for ORD-01", "design the
  API for order cancellation", "what are our API conventions", "update the
  API spec".
---

# paw-system-design

Before reading or writing any design page, load [the layout](references/layout.md). Load the other references when their page type is involved:

- [conventions.md](references/conventions.md): `_global/api.md`, `_global/data-model.md`, `_global/events.md`.
- [data-model.md](references/data-model.md): business interview, module ERD, entity pages.
- [ui.md](references/ui.md): module UI overview, screen pages.
- [api.md](references/api.md): module API overview, endpoint pages.
- [events.md](references/events.md): module events overview, event pages.

## Hard rules

1. **Never assume.** Resolve every undecided point with the `paw-grill` skill. Never infer an entity's behavior from its name.
2. **Approved stories only.** Design only for stories that are `approved` with Open questions `None.`. If a story is not, stop and list what is missing.
3. **Conventions first.** Design endpoint, entity, or event pages only after the matching `_global/` page is `approved`.
4. **Data model before API and events.** An endpoint or event page may link only entity pages that are `approved`.
5. **Screens are designed by mockup.** Screen pages are written by the `paw-mockup` skill after the user approves a mockup; never draft one without it.
6. **Approve only on the user's word.** Show every new or changed page before writing it. Set `approved` only on the user's explicit approval, after the validator passes.
7. **The tree shows what runs.** After implementation, pages must match the code. If the code differs from an approved page, stop and ask the user which is wrong; never silently change the page to match.

## Settings

Read `## paw` from the current project's CLAUDE.md: `vault` (design pages in `{vault}/design`, stories in `{vault}/specs`), `service`, and `services` (for `service` fields). If a needed key is missing, stop, ask the user for the value, and offer to add it to `## paw`.

## Set up conventions

Run when a `_global/` page the work needs is missing or not `approved`, before any other design work that needs it.

1. Read existing code, configs, and migrations for evidence of current conventions.
2. Resolve every project decision in [conventions.md](references/conventions.md) with `paw-grill`. If existing code contradicts a fixed rule or a decision, ask which to follow.
3. Draft the page from its template, show it, and write it with `status: draft` after the user approves.

## Design the data model

1. Read the stories: user story, ACs, business rules, NFRs.
2. Propose the entity list (new and changed entities, with their module and owning service). Confirm it with the user.
3. For each entity, run the business interview in [data-model.md](references/data-model.md) with `paw-grill`.
4. Draft the module ERD and each entity page from the templates. Show them; write after the user approves.
5. Validate.

## Design the API

1. For each AC that needs an interface, propose the endpoints. Every Data needs row of the stories' approved screen pages must be served by an endpoint:

   | Method | Path | Service | ACs | New / changed |
   |---|---|---|---|---|

   Confirm the list with the user.
2. Resolve every undecided point (authorization, request constraints, error cases, side effects, idempotency) with `paw-grill`.
3. Draft the module API overview and each endpoint page from the templates. Show them; write after the user approves.
4. Validate.

## Design events

1. For each AC that publishes or consumes an event, propose the events:

   | Event | Producer | Consumers | ACs | New / changed |
   |---|---|---|---|---|

   Confirm the list with the user.
2. Resolve every undecided point (trigger, payload, consumer actions and failure handling, ordering) with `paw-grill`.
3. Draft the module events overview and each event page from the templates. Show them; write after the user approves.
4. Validate.

## Change an approved page

1. Show the change as a diff. Apply it only after the user approves.
2. Search `{contracts}` (from `## paw`, if set) for contracts that reference the page, and list them in the report.

## Record a done contract

When a contract that implements design pages becomes `done`:

1. Compare each page the contract references with the implemented code. On any difference, stop and ask the user (hard rule 7).
2. Update the pages to match the code, and add a Changes entry to each: `- {YYYY-MM-DD} — {contract ID}: {summary}`.

## Validate

1. Run [the validator](scripts/validate.sh) from this skill's directory:

   ```bash
   scripts/validate.sh <design_dir> [specs_dir]
   ```

   It checks layout, filenames, frontmatter, headings, section order, required Behavior rows, the ERD diagram, event names, and Changes entries. With `specs_dir`, it also checks that module directories and referenced stories exist and that the stories are `approved`.
2. Check what the script cannot:
   - Every page follows `_global/` conventions.
   - Every AC named in an endpoint Summary has its failure paths in Errors.
   - Every query in an entity's business interview is served by an index or noted as not needing one.
   - Data access, Relationships, and Trigger links point to the right pages.
   - Every Data needs row on a screen page is served by an endpoint page.
   - Every event an endpoint's Behavior emits has an event page, and every consumer listed on an event page exists in `## paw`.
3. Report each error with its page path. Propose fixes; apply only those the user approves.
